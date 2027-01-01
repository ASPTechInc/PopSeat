# Privacy policy

Last updated: 31-12-2026

PopSeat is a free and open source software (FOSS) application for ordering cinema
concessions. This privacy policy explains what data the application handles and how.

## Summary

- PopSeat does not require an account or sign-in.
- It does not contain analytics, advertising or crash-reporting trackers.
- It does not ask for your name, contact details or payment details.
- When you check out, your seat number and order are sent to the cinema's order server, where only
  staff can read them.

## Data we process

- **Seat number**: the text you enter on the first screen.
- **Cart**: the products you add, with their quantities and prices.

Both are kept in memory while the application is open. The application does not save them on your device. Star
ratings are not saved or sent anywhere.

- **Settings**: the address of the order server, the theme, whether automatic updates are on and when
  the application last checked for one. These are saved on your device.
- **Backups**: a `.backup` file holds the settings and the cart, but not the seat number. It is not
  encrypted. You choose where to save it and the application sends it nowhere.

The application turns off Android's own cloud backup.

## Updates

**Update automatically** is off unless you turn it on. When it is on, the application asks GitHub once a day for
the newest version and downloads it. **Check for updates** does this once. GitHub receives your IP
address and its privacy policy applies. The F-Droid version of the application does not have this feature.

## The order server

You choose the order server in **Settings** or the person who built the application sets it in advance. Without
one, the application shows a sample menu, checkout is off and nothing is sent.

With one, the application gets the menu from it when you save the address and when you open the menu. As with
any website, the server receives your IP address.

## What is sent when you check out

Tapping **Checkout** sends the following to the order server:

- the seat number, with its seat code if the cinema uses them
- each product's name and quantity
- a random code, new for each order, so that trying again does not place the order twice

The server also receives your IP address. It uses it to limit how many orders
can be placed in a short time and may keep it in its logs.

The application cannot read orders back. Only the cinema's staff and the server's administrator can see
them. Do not enter personal information as your seat number.

Your seat number and cart are not sent if you do not check out.

## Showtime

The **Showtime** tab opens the cinema's website in a browser inside the application. The address comes from the order
server; the sample menu opens https://studio.blender.org/films/. That website's own privacy policy
applies. **Source code** and **Report a problem** in
Settings open GitHub in your browser.

## Permissions

PopSeat uses the **Internet** permission, to get the menu and send orders. The version from GitHub can
also ask to **install applications**, which it uses only for its updates. PopSeat has no access to your
contacts, location, camera or microphone and only to files that you choose.

## Data retention and deletion

- Closing the application deletes the seat number and cart from your device.
- Clearing the application's storage or uninstalling it deletes the settings.
- The order server deletes orders after 24 hours, unless its operator chooses another time.

## Children

PopSeat does not knowingly collect personal information from anyone, including children.

## Open source transparency

You can inspect the source code to verify how data is handled:

- Repository: https://github.com/ASPTechInc/PopSeat

## Changes to this policy

This policy may be updated over time to reflect application changes. The latest version is always kept in
the official repository.

## Contact

For privacy questions or concerns, open an issue at
https://github.com/ASPTechInc/PopSeat/issues (please do not include your personal data in it).
