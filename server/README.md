# PopSeat order server

Receives orders from the application and shows them only to cinema staff. It is
[PocketBase](https://pocketbase.io) (MIT licence) with the rules in this folder.

- The application can create orders but cannot read, change or delete any.
- Only accounts in the `staff` collection can see orders.
- The menu and prices come from `pb_hooks/menu.json`, never from the application.
- Orders are deleted after 24 hours.
- Each seat can place 5 orders a minute. Each IP address can send 120, because all customers on the
  cinema's Wi-Fi can share one. To change that, open Settings → Application → Rate limiting.
- An order that the application sends again, because the reply was lost, is saved only once.

## Hosting

GitHub tests this server on pull requests. Pushing a version tag, such as `v1.0.0`, publishes it as
`ghcr.io/asptechinc/popseat-orders`; ordinary pushes never do. GitHub cannot run it, though: GitHub Pages serves only static files and GitHub Actions jobs end. Run the image on
any Linux server with Docker and a domain name that points to it.

1. After pushing the first version tag, open the package on GitHub and make it
   public or sign in to `ghcr.io` on the server.
2. Create a secret for the seat codes and keep it safe: `openssl rand -hex 32`
3. Allow programs without root access to use ports 80 and 443. The server does not run as root and
   `--network host` uses the machine's own limit:

   ```bash
   echo net.ipv4.ip_unprivileged_port_start=80 | sudo tee /etc/sysctl.d/90-orders.conf
   sudo sysctl --system
   ```

4. Start the server. It gets an HTTPS certificate by itself:

   ```bash
   docker run -d --name orders --restart unless-stopped \
     --network host -v orders:/data \
     -e SEAT_SECRET=your-secret \
     ghcr.io/asptechinc/popseat-orders serve orders.example.com
   ```

5. Create the administrator:

   ```bash
   docker exec orders pocketbase --dir=/data superuser upsert you@example.com a-long-password
   ```

6. Sign in at `https://orders.example.com/_/`, add an account for each staff member under **staff**
   and see incoming orders under **orders**.
7. In the application, open **Settings** and enter `https://orders.example.com`.

To set the address in advance in release builds, open Settings → Secrets and variables → Actions →
Variables in the GitHub repository and add `ORDER_SERVER`.

The commands use `--network host`, so the server uses the machine's network directly. It sees each
customer's own IP address and it works alongside a VPN that blocks Docker's published ports. Open
ports 80 and 443 in the firewall. Host networking needs Linux; Docker Desktop has a setting for it.

## Your menu

Copy [`pb_hooks/menu.json`](pb_hooks/menu.json), change it and add this to the `docker run` command:

```bash
-v "$PWD/menu.json:/app/pb_hooks/menu.json:ro"
```

Restart the container after each change. The application shows the new menu the next time it opens the menu.

| Field      | What it is                                                                           |
| ---------- | ------------------------------------------------------------------------------------ |
| `currency` | Shown after each price                                                               |
| `website`  | Opened by the Showtime tab. Must start with `https://`                               |
| `tab`      | `combos`, `sweets` or `drinks`                                                       |
| `title`    | The heading above a row of combos                                                    |
| `name`     | Must be unique                                                                       |
| `image`    | A drawing from [`assets/images`](../assets/images), without `.webp`. Others show an icon |

## Seat codes

With `SEAT_SECRET` set, customers must enter the code printed on their seat, such as `A12-7k3f9a2c`.
This stops people ordering to a seat they have not seen. Print the codes with:

```bash
docker exec orders pocketbase --dir=/data --hooksDir=/app/pb_hooks seat-codes A1 A2 A3
```

Without `SEAT_SECRET`, a plain seat number such as `A12` is accepted.

## Settings

| Variable                | Default | What it does                             |
| ----------------------- | ------- | ---------------------------------------- |
| `SEAT_SECRET`           | none    | Turns on seat codes                      |
| `ORDER_RETENTION_HOURS` | 24      | How long orders are kept                 |

If a proxy handles HTTPS in front of the server, set its header under Settings → Application →
Trusted proxy. Otherwise all customers share one rate limit.

## Development

```bash
docker build --network host -t orders server
docker run --rm --network host orders serve --http=127.0.0.1:8090
```

In an Android emulator, enter `http://10.0.2.2:8090` in the application's Settings. `smoke_test.sh` checks a
running server with the sample menu.
