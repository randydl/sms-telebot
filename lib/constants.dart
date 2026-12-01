const appName = 'SMS Telebot';
const appLink = 'https://github.com/teslor/sms-telebot';
const appVersion = '0.8.5';
const mainChannel = 'sms_telebot/main';
// Event types selectable in rule filters ("push" is handled by its own app selection)
const filterTypes = ['sms', 'call'];

abstract final class ProviderId {
  static const telegram = 'telegram_bot';
  static const ntfy = 'ntfy_server';
  static const gotify = 'gotify_server';
  static const smtp = 'smtp_server';
  static const sms = 'sms_gateway';
}
const telegramUrl = 'https://api.telegram.org';
const ntfyUrl = 'https://ntfy.sh';
