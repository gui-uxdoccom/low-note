# Security Policy

Low Note is a small hobby project maintained by one person in their spare time. Security reports are welcome and taken seriously, but there is no guaranteed response time.

## Supported versions

Only the latest release receives fixes. If you built an older version, update first (`git pull`, then `./install.sh`) and check whether the problem is still there.

| Version | Supported |
|---|---|
| Latest release | Yes |
| Anything older | No |

## Reporting a vulnerability

Please do not open a public issue for a security problem, because that shows it to everyone before it can be fixed.

Instead, report it privately:

1. Open the repository's [Security tab](https://github.com/gui-uxdoccom/low-note/security).
2. Click **Report a vulnerability**.
3. Describe what you found, how to reproduce it, and which version and macOS release you used.

Only the maintainer can see the report.

## What to expect

- A reply when the maintainer next has time for the project, usually within a couple of weeks.
- If the problem is confirmed, a fix in a new release, with credit to you in the changelog unless you prefer to stay anonymous.
- If it is not considered a security problem, an explanation of why.

## What the app can and cannot do

Knowing the app's reach helps judge a report:

- It talks to one JBL speaker over Bluetooth LE, to read the battery level.
- It has no network code and collects no data.
- It stores one setting on your Mac: the identifier of the speaker it follows.
- It needs the Bluetooth permission, and optionally the notification permission.

Problems in the speaker's own firmware or in JBL's apps are outside this project; please report those to JBL.
