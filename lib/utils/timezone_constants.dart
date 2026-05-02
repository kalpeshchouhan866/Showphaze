class TimezoneConstants {
  static const Map<String, String> timezoneMap = {
    // 🇮🇳 India
    'IST': 'Asia/Kolkata',

    // 🇺🇸 United States
    'EST': 'America/New_York',
    'CST': 'America/Chicago',
    'MST': 'America/Denver',
    'PST': 'America/Los_Angeles',
    'AKST': 'America/Anchorage',
    'HST': 'Pacific/Honolulu',

    // 🇨🇦 Canada
    'AST': 'America/Halifax',
    'NST': 'America/St_Johns',

    // 🇬🇧 United Kingdom
    'GMT': 'Europe/London',
    'BST': 'Europe/London',

    // 🇪🇺 Europe
    'CET': 'Europe/Paris',
    'CEST': 'Europe/Berlin',
    'EET': 'Europe/Athens',
    'EEST': 'Europe/Athens',

    // 🇷🇺 Russia
    'MSK': 'Europe/Moscow',

    // 🇯🇵 Japan
    'JST': 'Asia/Tokyo',

    // 🇰🇷 South Korea
    'KST': 'Asia/Seoul',

    // 🇨🇳 China
    'CST-CHINA': 'Asia/Shanghai',

    // 🇸🇬 Singapore / Malaysia
    'SGT': 'Asia/Singapore',
    'MYT': 'Asia/Kuala_Lumpur',

    // 🇮🇩 Indonesia
    'WIB': 'Asia/Jakarta',
    'WITA': 'Asia/Makassar',
    'WIT': 'Asia/Jayapura',

    // 🇦🇺 Australia
    'AEST': 'Australia/Sydney',
    'ACST': 'Australia/Adelaide',
    'AWST': 'Australia/Perth',

    // 🇳🇿 New Zealand
    'NZST': 'Pacific/Auckland',

    // 🇧🇷 Brazil
    'BRT': 'America/Sao_Paulo',

    // 🇦🇷 Argentina
    'ART': 'America/Argentina/Buenos_Aires',

    // 🇿🇦 South Africa
    'SAST': 'Africa/Johannesburg',

    // 🇪🇬 Egypt
    'EET-EG': 'Africa/Cairo',

    // 🇦🇪 UAE
    'GST': 'Asia/Dubai',

    // 🇸🇦 Saudi Arabia
    'AST-SA': 'Asia/Riyadh',

    // 🇹🇷 Turkey
    'TRT': 'Europe/Istanbul',

    // 🇮🇷 Iran
    'IRST': 'Asia/Tehran',

    // 🇳🇵 Nepal
    'NPT': 'Asia/Kathmandu',

    // 🇲🇲 Myanmar
    'MMT': 'Asia/Yangon',

    // 🇹🇭 Thailand
    'ICT': 'Asia/Bangkok',

    // 🇻🇳 Vietnam
    'VST': 'Asia/Ho_Chi_Minh',

    // 🇵🇭 Philippines
    'PHT': 'Asia/Manila',

    // 🇭🇰 Hong Kong
    'HKT': 'Asia/Hong_Kong',

    // 🇮🇱 Israel
    'IST-IL': 'Asia/Jerusalem',

    // 🇲🇽 Mexico
    'CST-MX': 'America/Mexico_City',
  };

  static String getCurrentTimezone() {
    String timeZoneName = DateTime.now().timeZoneName;
    return timezoneMap[timeZoneName] ?? 'UTC';
  }
}