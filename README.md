# :outbox_tray: SMS Telebot

[![Get It on](https://img.shields.io/badge/IzzyOnDroid-00d3ff?style=flat&logo=android&label=Get%20It%20on&logoColor=white&labelColor=589606)](https://apt.izzysoft.de/packages/com.teslor.sms_telebot)
[![Privacy Policy](https://img.shields.io/badge/Privacy%20Policy-589606)](./PRIVACY_POLICY.md)

SMS Telebot is an Android app that automatically forwards incoming SMS, calls, and push notifications to Telegram bots, ntfy topics, Gotify servers, SMTP email addresses, or phone numbers via SMS.

## :star: Features

* **Flexible Forwarding Rules**: Create as many forwarding rules as you need and route events to a Telegram bot, an ntfy server, a Gotify server, an SMTP server, or a phone number (via SMS). You can add multiple destinations!

* **Event Selection**: Choose exactly what to forward: incoming SMS, calls, and push notifications.

* **Lock-Screen Gate**: Optionally forward only while the screen is locked or off. Events received while you are actively using the device are dropped, so the app stays silent when you can already see the notifications yourself.

* **Event Filters**: Each rule selects which events it forwards — SMS, calls, and push notifications — via checkboxes. Push notifications can be narrowed down to individual apps.

* **Customizable Message Formats**: Customize forwarded message titles and content for each event type and destination.

* **Always-on Background Mode**: Keep monitoring active with a persistent notification for maximum delivery reliability on stricter Android builds.

* **Auto Retry**: If forwarding fails because of temporary issues (like no internet), the app automatically retries in the background.

* **Secure Storage**: Passwords and tokens are stored in encrypted form for better security.

## :hammer_and_wrench: Getting Started

* **Set Up Telegram**: If you do not have a bot yet, create one with [@BotFather](https://t.me/BotFather) (quick and free), then open a chat with your bot and send any message so the app can fetch chat ID automatically.

* **Set Up ntfy**: Pick a topic name on any ntfy server (e.g., ntfy.sh or your own instance). To ensure privacy, use a long, random string so that no one else can subscribe to your topic.

* **Set Up Gotify**: Create an application in your Gotify server (Apps → Create app) and copy its token. Enter your server URL and the token in the rule settings.

* **Set Up SMTP**: Use any SMTP-enabled email account (for example Gmail). A dedicated mailbox is recommended, and in most cases you will need an app password from your email account security settings.

* **Choose Events**: In the app settings, pick the events you want to forward, grant required permissions, and save your changes.

* **Create Forwarding Rules**: Create one or more forwarding rules by selecting a destination (Telegram, ntfy, Gotify, SMTP, or SMS). Test each configuration, save it, and then enable it from the rules list.

* **Start Forwarding**: All set! Tap 'Start' to begin forwarding your messages and events.

* **Customize Format (advanced)**: Replace the default format for forwarded messages with your own! The [`templates`](templates) folder contains ready-to-use examples. Download and edit any template. See the format description in the [`basic template`](templates/message_basic.jsonc). Then copy its contents and just paste them into the app.

## :mag: Using Filters

Each forwarding rule has its own filter tab with checkboxes for the event types it forwards: SMS, calls, and push notifications. Every rule can therefore route a different subset of events to its own destination.

* **Push notifications** can be expanded to per-app checkboxes: check individual apps to forward only those, or keep the parent box checked and uncheck apps to exclude them.

* **Newly installed apps** are included automatically while the push parent box is fully checked, so a "everything else" rule keeps catching new apps.

* A new rule has everything checked by default. A rule with nothing checked forwards nothing.

## :memo: Important Notes

* **OS Variations**: Android vendors apply background limits and security policies differently, so behavior may vary across devices and OS versions.

* **Battery Optimization**: The app runs in the background, which may cause the system to restrict its functionality to conserve battery. To avoid this, consider disabling battery optimization for the app in your device settings.

* **Permissions**: All permissions are requested on-demand, strictly when you enable a specific feature that requires them (e.g., enabling SMS forwarding will prompt for SMS access).

* **Security & Transparency**: Because the app automates SMS and event forwarding, some security scanners or Play Protect might trigger a false positive, incorrectly identifying the app as a potential threat. The app is entirely open-source, contains zero trackers or hidden servers, and routes data strictly to user-configured destinations. For full details, see the [Privacy Policy](PRIVACY_POLICY.md) and [Security Policy](SECURITY.md).

* **Chinese Firmwares**: On firmwares with aggressive background management (often found on some Chinese-brand devices), enabling always-on background mode is recommended for reliable delivery. It keeps the app running as a foreground service with a persistent notification, making it much less likely that the system silently pauses monitoring.

* **Verification Codes**: On Huawei EMUI or Xiaomi MIUI, you may need to turn off Verification Code Protection to forward SMS with verification codes, but be aware that doing so can pose a security risk.

## Support

If you find SMS Telebot useful, any [support](DONATE.md) is much appreciated. Your contributions help maintain the app and develop new features.

## License

Copyright (c) 2025-2026 Pavel D. (teslor)

This project is licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)**.  
See the [LICENSE](LICENSE) file for the full text.

### Commercial Use & Customization

If you represent a company and wish to use **SMS Telebot** in a closed-source commercial environment without AGPL restrictions, or if you need a **White-Label build**, please contact me for a **Commercial License**.
