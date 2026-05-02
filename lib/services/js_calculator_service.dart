import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:flutter_js/flutter_js.dart';
import 'dart:convert';

import 'package:showphaze/network/model/new_request_details_position_list.dart';

class JsCalculatorService {
  static JsCalculatorService? _instance;
  static JsCalculatorService get instance {
    _instance ??= JsCalculatorService._();
    return _instance!;
  }

  JsCalculatorService._();

  JavascriptRuntime? _jsRuntime;
  bool _isJsLoaded = false;

  bool get isJsLoaded => _isJsLoaded;

  Future<void> initializeJavaScript() async {
    try {
      _jsRuntime = getJavascriptRuntime();

      // Setup code with FIXED convertTime implementation
      String setupCode = '''
        // Polyfill and helper functions for bundled code
        var __create = Object.create;
        var __defProp = Object.defineProperty;
        var __getOwnPropDesc = Object.getOwnPropertyDescriptor;
        var __getOwnPropNames = Object.getOwnPropertyNames;
        var __getProtoOf = Object.getPrototypeOf;
        var __hasOwnProp = Object.prototype.hasOwnProperty;
        
        var __export = function(target, all) {
          for (var name in all)
            __defProp(target, name, { get: all[name], enumerable: true });
        };
        
        var __copyProps = function(to, from, except, desc) {
          if (from && typeof from === "object" || typeof from === "function") {
            for (let key of __getOwnPropNames(from))
              if (!__hasOwnProp.call(to, key) && key !== except)
                __defProp(to, key, { get: function() { return from[key]; }, enumerable: !(desc = __getOwnPropDesc(from, key)) || desc.enumerable });
          }
          return to;
        };
        
        var __toESM = function(mod, isNodeMode, target) {
          target = mod != null ? __create(__getProtoOf(mod)) : {};
          var result = __copyProps(
            isNodeMode || !mod || !mod.__esModule ? __defProp(target, "default", { value: mod, enumerable: true }) : target,
            mod
          );
          return result;
        };
        
        var __toCommonJS = function(mod) {
          return __copyProps(__defProp({}, "__esModule", { value: true }), mod);
        };

        // Create module system
        var module = { exports: {} };
        var exports = module.exports;
        
        // FIXED: Proper timezone offset calculation
        var getTimezoneOffset = function(timezone, date) {
        // Timezone offsets (comprehensive list)
        var offsets = {
          // Americas
          'America/Los_Angeles': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 10) {
              if (month > 2 && month < 10) return -7; // PDT
            }
            return -8; // PST
          },
          'America/New_York': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 10) {
              if (month > 2 && month < 10) return -4; // EDT
            }
            return -5; // EST
          },
          'America/Chicago': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 10) {
              if (month > 2 && month < 10) return -5; // CDT
            }
            return -6; // CST
          },
          'America/Denver': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 10) {
              if (month > 2 && month < 10) return -6; // MDT
            }
            return -7; // MST
          },
          'America/Phoenix': function(d) { return -7; }, // No DST
          'America/Anchorage': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 10) {
              if (month > 2 && month < 10) return -8; // AKDT
            }
            return -9; // AKST
          },
          'America/Toronto': function(d) {
            var year = d.getUTCFullYear();
            var month = d.getUTCMonth(); // 0-based: March=2, November=10
            var day = d.getUTCDate();

            // Before March = EST
            if (month < 2) return -5;

            // After October = EST
            if (month > 10) return -5;

            // DST starts: 2nd Sunday of March at 2:00 AM
            if (month === 2) {
              var firstDay = new Date(Date.UTC(year, 2, 1)).getUTCDay(); // 0=Sun
              var secondSunday = 8 + ((7 - firstDay) % 7); // 2nd Sunday date
              if (day < secondSunday) return -5; // Before 2nd Sunday = EST
              if (day === secondSunday && d.getUTCHours() < 7) return -5; // Before 2AM local (2AM EST = 7AM UTC)
              return -4; // EDT
            }

            // DST ends: 1st Sunday of November at 2:00 AM
            if (month === 10) {
              var firstDay = new Date(Date.UTC(year, 10, 1)).getUTCDay();
              var firstSunday = 1 + ((7 - firstDay) % 7); // 1st Sunday date
              if (day < firstSunday) return -4; // Before 1st Sunday = EDT
              if (day === firstSunday && d.getUTCHours() < 6) return -4; // Before 2AM local (2AM EDT = 6AM UTC)
              return -5; // EST
            }

            // April through October = EDT
            return -4;
          },
          'America/Vancouver': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 10) {
              if (month > 2 && month < 10) return -7; // PDT
            }
            return -8; // PST
          },
          'America/Mexico_City': function(d) {
            var month = d.getUTCMonth();
            if (month >= 3 && month <= 9) return -5; // CDT
            return -6; // CST
          },
          'America/Sao_Paulo': function(d) { return -3; },
          'America/Buenos_Aires': function(d) { return -3; },
          'America/Bogota': function(d) { return -5; },
          'America/Lima': function(d) { return -5; },
          'America/Santiago': function(d) { return -3; },
          'America/Caracas': function(d) { return -4; },
          'America/Havana': function(d) { return -5; },
          'America/Panama': function(d) { return -5; },
          'America/Jamaica': function(d) { return -5; },
          'America/Costa_Rica': function(d) { return -6; },
          'America/Guatemala': function(d) { return -6; },
          'America/Tegucigalpa': function(d) { return -6; },
          'America/Managua': function(d) { return -6; },
          'America/El_Salvador': function(d) { return -6; },
          'America/Montevideo': function(d) { return -3; },
          'America/Asuncion': function(d) { return -4; },
          'America/La_Paz': function(d) { return -4; },
          'America/Guayaquil': function(d) { return -5; },
          
          // Europe
          'Europe/London': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 1; // BST
            return 0; // GMT
          },
          'Europe/Paris': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Berlin': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Madrid': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Rome': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Amsterdam': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Brussels': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Zurich': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Stockholm': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Oslo': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Copenhagen': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Warsaw': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Vienna': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Prague': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Budapest': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 2; // CEST
            return 1; // CET
          },
          'Europe/Helsinki': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 3; // EEST
            return 2; // EET
          },
          'Europe/Kiev': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 3; // EEST
            return 2; // EET
          },
          'Europe/Bucharest': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 3; // EEST
            return 2; // EET
          },
          'Europe/Moscow': function(d) { return 3; }, // No DST
          'Europe/Istanbul': function(d) { return 3; },
          'Europe/Athens': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 3; // EEST
            return 2; // EET
          },
          'Europe/Lisbon': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 1; // WEST
            return 0; // WET
          },
          'Europe/Dublin': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 1; // IST
            return 0; // GMT
          },
          
          // Asia
          'Asia/Kolkata': function(d) { return 5.5; }, // IST
          'Asia/Calcutta': function(d) { return 5.5; }, // IST (old name)
          'Asia/Mumbai': function(d) { return 5.5; }, // IST
          'Asia/New_Delhi': function(d) { return 5.5; }, // IST
          'Asia/Chennai': function(d) { return 5.5; }, // IST
          'Asia/Bangalore': function(d) { return 5.5; }, // IST
          'Asia/Hyderabad': function(d) { return 5.5; }, // IST
          'Asia/Dubai': function(d) { return 4; }, // GST
          'Asia/Abu_Dhabi': function(d) { return 4; }, // GST
          'Asia/Muscat': function(d) { return 4; }, // GST
          'Asia/Singapore': function(d) { return 8; }, // SGT
          'Asia/Hong_Kong': function(d) { return 8; }, // HKT
          'Asia/Shanghai': function(d) { return 8; }, // CST
          'Asia/Beijing': function(d) { return 8; }, // CST
          'Asia/Chongqing': function(d) { return 8; }, // CST
          'Asia/Urumqi': function(d) { return 6; }, // XJT (Western China)
          'Asia/Tokyo': function(d) { return 9; }, // JST
          'Asia/Seoul': function(d) { return 9; }, // KST
          'Asia/Pyongyang': function(d) { return 9; }, // KST
          'Asia/Bangkok': function(d) { return 7; }, // ICT
          'Asia/Ho_Chi_Minh': function(d) { return 7; }, // ICT
          'Asia/Saigon': function(d) { return 7; }, // ICT (old name)
          'Asia/Hanoi': function(d) { return 7; }, // ICT
          'Asia/Jakarta': function(d) { return 7; }, // WIB (Western Indonesia)
          'Asia/Makassar': function(d) { return 8; }, // WITA (Central Indonesia)
          'Asia/Jayapura': function(d) { return 9; }, // WIT (Eastern Indonesia)
          'Asia/Pontianak': function(d) { return 7; }, // WIB
          'Asia/Manila': function(d) { return 8; }, // PHT
          'Asia/Taipei': function(d) { return 8; }, // CST
          'Asia/Kuala_Lumpur': function(d) { return 8; }, // MYT
          'Asia/Brunei': function(d) { return 8; }, // BNT
          'Asia/Karachi': function(d) { return 5; }, // PKT
          'Asia/Dhaka': function(d) { return 6; }, // BDT
          'Asia/Colombo': function(d) { return 5.5; }, // LKT
          'Asia/Kathmandu': function(d) { return 5.75; }, // NPT
          'Asia/Katmandu': function(d) { return 5.75; }, // NPT (old name)
          'Asia/Tehran': function(d) { return 3.5; }, // IRST
          'Asia/Jerusalem': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 3; // IDT
            return 2; // IST
          },
          'Asia/Riyadh': function(d) { return 3; }, // AST
          'Asia/Kuwait': function(d) { return 3; }, // AST
          'Asia/Bahrain': function(d) { return 3; }, // AST
          'Asia/Qatar': function(d) { return 3; }, // AST
          'Asia/Baghdad': function(d) { return 3; }, // AST
          'Asia/Amman': function(d) { return 2; }, // EET
          'Asia/Beirut': function(d) { return 2; }, // EET
          'Asia/Damascus': function(d) { return 2; }, // EET
          'Asia/Nicosia': function(d) { return 2; }, // EET
          'Asia/Tbilisi': function(d) { return 4; }, // GET
          'Asia/Yerevan': function(d) { return 4; }, // AMT
          'Asia/Baku': function(d) { return 4; }, // AZT
          'Asia/Tashkent': function(d) { return 5; }, // UZT
          'Asia/Almaty': function(d) { return 6; }, // ALMT
          'Asia/Bishkek': function(d) { return 6; }, // KGT
          'Asia/Ashgabat': function(d) { return 5; }, // TMT
          'Asia/Dushanbe': function(d) { return 5; }, // TJT
          'Asia/Kabul': function(d) { return 4.5; }, // AFT
          'Asia/Yangon': function(d) { return 6.5; }, // MMT
          'Asia/Rangoon': function(d) { return 6.5; }, // MMT (old name)
          'Asia/Phnom_Penh': function(d) { return 7; }, // ICT
          'Asia/Vientiane': function(d) { return 7; }, // ICT
          'Asia/Ulaanbaatar': function(d) { return 8; }, // ULAT
          'Asia/Vladivostok': function(d) { return 10; }, // VLAT
          'Asia/Irkutsk': function(d) { return 8; }, // IRKT
          'Asia/Krasnoyarsk': function(d) { return 7; }, // KRAT
          'Asia/Novosibirsk': function(d) { return 7; }, // NOVT
          'Asia/Omsk': function(d) { return 6; }, // OMST
          'Asia/Yekaterinburg': function(d) { return 5; }, // YEKT
          'Asia/Sakhalin': function(d) { return 11; }, // SAKT
          'Asia/Magadan': function(d) { return 11; }, // MAGT
          'Asia/Kamchatka': function(d) { return 12; }, // PETT
          
          // Africa
          'Africa/Cairo': function(d) { return 2; }, // EET
          'Africa/Johannesburg': function(d) { return 2; }, // SAST
          'Africa/Lagos': function(d) { return 1; }, // WAT
          'Africa/Nairobi': function(d) { return 3; }, // EAT
          'Africa/Casablanca': function(d) { return 1; }, // WEST
          'Africa/Algiers': function(d) { return 1; }, // CET
          'Africa/Tunis': function(d) { return 1; }, // CET
          'Africa/Accra': function(d) { return 0; }, // GMT
          'Africa/Dakar': function(d) { return 0; }, // GMT
          'Africa/Abidjan': function(d) { return 0; }, // GMT
          'Africa/Khartoum': function(d) { return 2; }, // CAT
          'Africa/Addis_Ababa': function(d) { return 3; }, // EAT
          'Africa/Dar_es_Salaam': function(d) { return 3; }, // EAT
          'Africa/Kampala': function(d) { return 3; }, // EAT
          'Africa/Lusaka': function(d) { return 2; }, // CAT
          'Africa/Harare': function(d) { return 2; }, // CAT
          'Africa/Maputo': function(d) { return 2; }, // CAT
          'Africa/Windhoek': function(d) { return 2; }, // CAT
          'Africa/Kinshasa': function(d) { return 1; }, // WAT
          'Africa/Luanda': function(d) { return 1; }, // WAT
          'Africa/Libreville': function(d) { return 1; }, // WAT
          'Africa/Tripoli': function(d) { return 2; }, // EET
          
          // Oceania
          'Australia/Sydney': function(d) {
            var month = d.getUTCMonth();
            if (month >= 9 || month <= 3) return 11; // AEDT
            return 10; // AEST
          },
          'Australia/Melbourne': function(d) {
            var month = d.getUTCMonth();
            if (month >= 9 || month <= 3) return 11; // AEDT
            return 10; // AEST
          },
          'Australia/Brisbane': function(d) { return 10; }, // No DST
          'Australia/Perth': function(d) { return 8; }, // AWST
          'Australia/Adelaide': function(d) {
            var month = d.getUTCMonth();
            if (month >= 9 || month <= 3) return 10.5; // ACDT
            return 9.5; // ACST
          },
          'Australia/Darwin': function(d) { return 9.5; }, // No DST
          'Australia/Hobart': function(d) {
            var month = d.getUTCMonth();
            if (month >= 9 || month <= 3) return 11; // AEDT
            return 10; // AEST
          },
          'Australia/Canberra': function(d) {
            var month = d.getUTCMonth();
            if (month >= 9 || month <= 3) return 11; // AEDT
            return 10; // AEST
          },
          'Pacific/Auckland': function(d) {
            var month = d.getUTCMonth();
            if (month >= 8 || month <= 3) return 13; // NZDT
            return 12; // NZST
          },
          'Pacific/Wellington': function(d) {
            var month = d.getUTCMonth();
            if (month >= 8 || month <= 3) return 13; // NZDT
            return 12; // NZST
          },
          'Pacific/Fiji': function(d) { return 12; },
          'Pacific/Honolulu': function(d) { return -10; }, // HST
          'Pacific/Guam': function(d) { return 10; }, // ChST
          'Pacific/Saipan': function(d) { return 10; }, // ChST
          'Pacific/Port_Moresby': function(d) { return 10; }, // PGT
          'Pacific/Noumea': function(d) { return 11; }, // NCT
          'Pacific/Majuro': function(d) { return 12; }, // MHT
          'Pacific/Tahiti': function(d) { return -10; }, // TAHT
          'Pacific/Pago_Pago': function(d) { return -11; }, // SST
          'Pacific/Midway': function(d) { return -11; }, // SST
          'Pacific/Wake': function(d) { return 12; }, // WAKT
          'Pacific/Tongatapu': function(d) { return 13; }, // TOT
          'Pacific/Apia': function(d) { return 13; }, // WST
          
          // Atlantic
          'Atlantic/Azores': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 9) return 0; // AZOST
            return -1; // AZOT
          },
          'Atlantic/Cape_Verde': function(d) { return -1; }, // CVT
          'Atlantic/Reykjavik': function(d) { return 0; }, // GMT
          'Atlantic/Bermuda': function(d) {
            var month = d.getUTCMonth();
            if (month >= 2 && month <= 10) return -3; // ADT
            return -4; // AST
          },
          
          // UTC variants
          'UTC': function(d) { return 0; },
          'GMT': function(d) { return 0; },
          'Etc/GMT': function(d) { return 0; },
          'Etc/UTC': function(d) { return 0; }
        };
        
        if (offsets[timezone]) {
          return offsets[timezone](date);
        }
        return 0; // Default to UTC
      };
        
        // Add require stub for libraries
        var require = function(name) {
          if (name === 'dayjs' || name.startsWith('dayjs/')) {
            return { 
              default: function(dateStr) {
                var date = dateStr ? new Date(dateStr) : new Date();
                return { 
                  format: function(fmt) { 
                    if (!fmt) return date.toISOString();
                    // Simple format implementation
                    var d = date;
                    var formats = {
                      'YYYY': d.getFullYear(),
                      'MM': String(d.getMonth() + 1).padStart(2, '0'),
                      'DD': String(d.getDate()).padStart(2, '0'),
                      'HH': String(d.getHours()).padStart(2, '0'),
                      'hh': String(d.getHours() % 12 || 12).padStart(2, '0'),
                      'mm': String(d.getMinutes()).padStart(2, '0'),
                      'ss': String(d.getSeconds()).padStart(2, '0'),
                      'a': d.getHours() >= 12 ? 'PM' : 'AM',
                      'A': d.getHours() >= 12 ? 'PM' : 'AM'
                    };
                    var result = fmt;
                    for (var key in formats) {
                      result = result.replace(key, formats[key]);
                    }
                    return result;
                  },
                  isValid: function() { return !isNaN(date.getTime()); },
                  toDate: function() { return date; },
                  toISO: function() { return date.toISOString(); }
                }; 
              },
              extend: function() {}
            };
          }
          
          if (name === 'luxon') {
            return { 
              DateTime: {
                fromISO: function(dateStr, options) {
                  var date = new Date(dateStr);
                  return {
                    setZone: function(timezone) {
                      // This is the key fix - properly convert timezone
                      var offset = getTimezoneOffset(timezone, date);
                      var localDate = new Date(date.getTime() + offset * 60 * 60 * 1000);
                      
                      return { 
                        toISO: function() { 
                          // Return the converted date as ISO string
                          var year = localDate.getUTCFullYear();
                          var month = String(localDate.getUTCMonth() + 1).padStart(2, '0');
                          var day = String(localDate.getUTCDate()).padStart(2, '0');
                          var hours = String(localDate.getUTCHours()).padStart(2, '0');
                          var minutes = String(localDate.getUTCMinutes()).padStart(2, '0');
                          var seconds = String(localDate.getUTCSeconds()).padStart(2, '0');
                          var ms = String(localDate.getUTCMilliseconds()).padStart(3, '0');
                          
                          return year + '-' + month + '-' + day + 'T' + 
                                 hours + ':' + minutes + ':' + seconds + '.' + ms + 'Z';
                        }
                      };
                    }
                  };
                }
              }
            };
          }
          
          if (name === 'lodash') {
            return {
              default: {
                chain: function(arr) { 
                  return { 
                    groupBy: function() { return { value: function() { return []; } }; },
                    value: function() { return arr || []; } 
                  }; 
                },
                sumBy: function(arr, fn) { 
                  if (!arr) return 0;
                  return arr.reduce(function(sum, item) {
                    return sum + (typeof fn === 'function' ? fn(item) : (item[fn] || 0));
                  }, 0);
                },
                isUndefined: function(val) { return val === undefined; },
                parseInt: parseInt
              },
              chain: function(arr) { 
                return { 
                  groupBy: function() { return { value: function() { return []; } }; },
                  value: function() { return arr || []; } 
                }; 
              },
              sumBy: function(arr, fn) { 
                if (!arr) return 0;
                return arr.reduce(function(sum, item) {
                  return sum + (typeof fn === 'function' ? fn(item) : (item[fn] || 0));
                }, 0);
              },
              isUndefined: function(val) { return val === undefined; },
              parseInt: parseInt
            };
          }
          return {};
        };
        
        // Add console if not available
        if (typeof console === 'undefined') {
          var console = { 
            log: function(msg) { 
              return JSON.stringify(msg); 
            },
            error: function(msg) {
              return JSON.stringify(msg);
            }
          };
        }
        
        // Override the broken convertTime function after loading the bundle
        var fixConvertTime = function() {
          if (module.exports && module.exports.convertTime) {
            // Store original for fallback
            var originalConvertTime = module.exports.convertTime;
            
            // Replace with working implementation
            module.exports.convertTime = function(params) {
              var dateStr = params.dateStr;
              var timezone = params.timezone;
              
              // console.log("Fixed convertTime", { dateStr: dateStr, timezone: timezone });
              
              try {
                if (!dateStr) {
                  return dateStr;
                }
                
                // Parse the UTC date
                var date = new Date(dateStr);
                if (isNaN(date.getTime())) {
                  console.error("Invalid date:", dateStr);
                  return dateStr;
                }
                
                // Get timezone offset
                var offset = getTimezoneOffset(timezone, date);
                
                // Apply offset to get local time
                var localDate = new Date(date.getTime() + offset * 60 * 60 * 1000);
                
                // Format as ISO string
                var year = localDate.getUTCFullYear();
                var month = String(localDate.getUTCMonth() + 1).padStart(2, '0');
                var day = String(localDate.getUTCDate()).padStart(2, '0');
                var hours = String(localDate.getUTCHours()).padStart(2, '0');
                var minutes = String(localDate.getUTCMinutes()).padStart(2, '0');
                var seconds = String(localDate.getUTCSeconds()).padStart(2, '0');
                var ms = String(localDate.getUTCMilliseconds()).padStart(3, '0');
                
                var returnVal = year + '-' + month + '-' + day + 'T' + 
                               hours + ':' + minutes + ':' + seconds + '.' + ms + 'Z';
                
                // console.log("Fixed convertTime-returnVal", { returnVal: returnVal });
                return returnVal;
                
              } catch (error) {
                console.error("Error in convertTime:", error);
                return dateStr;
              }
            };
          }
        };
      ''';

      _jsRuntime!.evaluate(setupCode);

      // Load the JavaScript bundle
      String jsCode = await rootBundle.loadString('assets/js/index.cjs');
      _jsRuntime!.evaluate(jsCode);

      // Fix the convertTime function after bundle is loaded
      _jsRuntime!.evaluate('fixConvertTime();');

      // Verify functions are loaded
      String verifyCode = '''
        var calcFullAndOtEstimate = module.exports.calcFullAndOtEstimate;
        var convertTime = module.exports.convertTime;
        var result = {
          calcLoaded: typeof calcFullAndOtEstimate === 'function',
          convertLoaded: typeof convertTime === 'function'
        };
        JSON.stringify(result);
      ''';

      final verifyResult = _jsRuntime!.evaluate(verifyCode);
      final verification = json.decode(verifyResult.stringResult);

      if (verification['calcLoaded'] == true &&
          verification['convertLoaded'] == true) {
        _isJsLoaded = true;
        // print('JavaScript functions loaded and patched successfully');

        // Test the convertTime function
        // _testConvertTime();
      }
    } catch (e) {
      log('Error loading JavaScript: $e');
      _isJsLoaded = false;
    }
  }

  Map<String, double> calcFullAndOtEstimateJs({
    required num? halfDayHours,
    required num? halfDayHoursData,
    required num? fullDayHours,
    required num? overTimeHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    required bool isHalfDay,
    required bool isHourlyRate,
    required int? firstBreak,
    TravelDayDetails? travelDays,
    bool isClient = false,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return {'fullTimeEstimate': 0, 'overTimeEstimate': 0, 'totalEstimate': 0};
    }

    try {
      // Convert travelDays to JSON string with proper escaping
      String travelDaysJson =
          travelDays != null ? jsonEncode(travelDays.toJson()) : 'null';

      // Escape backticks if any exist in the JSON
      travelDaysJson = travelDaysJson.replaceAll('`', '\\`');

      String jsCall = '''
      (function() {
        try {
          var terms = {
            halfDay: ${halfDayHours ?? 0},
            fullDay: ${fullDayHours ?? 0},
            overTime: ${overTimeHours ?? 0}
          };
          
          var data = {
            start: ${timeIn != null ? '"$timeIn"' : 'null'},
            end: ${timeOut != null ? '"$timeOut"' : 'null'},
            timezone: "${eventTimezone ?? 'UTC'}",
            numberOfHours: ${numberOfHours ?? 'null'},
            travelDays: $travelDaysJson === 'null' ? null : JSON.parse(\`$travelDaysJson\`),
            isClient: $isClient,
            halfDay: ${halfDayHoursData ?? 0},
            fullDay: ${fullDayHours ?? 0},
          };
          
          var breaks = {
            firstBreak: ${firstBreak ?? 0},
            secondBreak: 0
          };
          
          var result = module.exports.calcFullAndOtEstimate({
            terms: terms,
            appliedRate: $appliedRate,
            data: data,
            breaks: breaks,
            isHalfDay: $isHalfDay,
            isHourlyRate: $isHourlyRate
          });
          
          return JSON.stringify({
            fullTimeEstimate: result.fullTimeEstimate || 0,
            overTimeEstimate: result.overTimeEstimate || 0,
            overT: result.overT || 0,
            hours: result.hours || 0,
            otHours: result.otHours || 0,
            dtHours: result.dtHours || 0,
            travelAmount: result.travelAmount || 0
          });
        } catch(e) {
          return JSON.stringify({
            fullTimeEstimate: 0,
            overTimeEstimate: 0,
            error: e.toString()
          });
        }
      })()
    ''';

      // print(jsCall);

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        final Map<String, dynamic> resultMap =
            json.decode(jsResult.stringResult);

        if (resultMap.containsKey('error')) {
          log('JS Calculation error: ${resultMap['error']}');
        }

        double fullTime = (resultMap['fullTimeEstimate'] ?? 0).toDouble();
        double overTime = (resultMap['overTimeEstimate'] ?? 0).toDouble();
        double travelAmount = (resultMap['travelAmount'] ?? 0).toDouble();

        return {
          'fullTimeEstimate': fullTime,
          'overTimeEstimate': overTime,
          'totalEstimate': fullTime + overTime + travelAmount,
          'travelAmount': travelAmount
        };
      }
    } catch (e) {
      log('Error in calculateEstimateWithJS: $e');
    }

    return {'fullTimeEstimate': 0, 'overTimeEstimate': 0, 'totalEstimate': 0};
  }

  Map<String, double> calcFullAndOtEstimatePRJs({
    required num? halfDayHours,
    required num? fullDayHours,
    required num? overTimeHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    required bool isHalfDay,
    required bool isHourlyRate,
    required int? firstBreak,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return {'fullTimeEstimate': 0, 'overTimeEstimate': 0, 'totalEstimate': 0};
    }

    try {
      String jsCall = '''
        (function() {
          try {
            var terms = {
              halfDay: ${halfDayHours ?? 0},  // Always pass the halfDayHours
              fullDay: ${fullDayHours ?? 0},  // Always pass the fullDayHours
              overTime: ${overTimeHours ?? 0}
            };
            
            var data = {
              start: ${timeIn != null ? '"$timeIn"' : 'null'},
              end: ${timeOut != null ? '"$timeOut"' : 'null'},
              timezone: "${eventTimezone ?? 'UTC'}",
              numberOfHours: ${numberOfHours ?? 'null'}
            };
            
            var breaks = {
              firstBreak: ${firstBreak ?? 0},
              secondBreak: 0
            };
            
            // console.log("Calling calcFullAndOtEstimate with:", JSON.stringify({
            //   terms: terms,
            //   appliedRate: $appliedRate,
            //   data: data,
            //   isHalfDay: $isHalfDay,
            //   isHourlyRate: $isHourlyRate
            // }));
            
            var result = module.exports.calcFullAndOtEstimate({
              terms: terms,
              appliedRate: $appliedRate,
              data: data,
              breaks: breaks,
              isHalfDay: $isHalfDay,
              isHourlyRate: $isHourlyRate
            });
            
            return JSON.stringify({
              fullTimeEstimate: result.fullTimeEstimate || 0,
              overTimeEstimate: result.overTimeEstimate || 0,
              overT: result.overT || 0,
              hours: result.hours || 0,
              otHours: result.otHours || 0,
              dtHours: result.dtHours || 0
            });
          } catch(e) {
            return JSON.stringify({
              fullTimeEstimate: 0,
              overTimeEstimate: 0,
              error: e.toString()
            });
          }
        })()
      ''';

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        final Map<String, dynamic> resultMap =
            json.decode(jsResult.stringResult);

        if (resultMap.containsKey('error')) {
          log('JS Calculation error: ${resultMap['error']}');
        }

        double fullTime = (resultMap['fullTimeEstimate'] ?? 0).toDouble();
        double overTime = (resultMap['overTimeEstimate'] ?? 0).toDouble();

        return {
          'fullTimeEstimate': fullTime,
          'overTimeEstimate': overTime,
          'totalEstimate': (fullTime + overTime) * 1.2,
        };
      }
    } catch (e) {
      log('Error in calculateEstimateWithJS: $e');
    }

    return {'fullTimeEstimate': 0, 'overTimeEstimate': 0, 'totalEstimate': 0};
  }

  void dispose() {
    _jsRuntime?.dispose();
  }

  Map<String, double> calcEstimateSowJs({
    required int? halfDayHours,
    required int? halfDayHoursData,
    required int? fullDayHours,
    required int? overTimeHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    required bool isHalfDay,
    required bool isHourlyRate,
    required int? firstBreak,
    TravelDayDetails? travelDays,
    bool isClient = false,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return {'totalEstimate': 0};
    }

    try {
      // Convert travelDays to JSON string with proper escaping
      String travelDaysJson =
          travelDays != null ? jsonEncode(travelDays.toJson()) : 'null';

      // Escape backticks if any exist in the JSON
      travelDaysJson = travelDaysJson.replaceAll('`', '\\`');

      String jsCall = '''
      (function() {
        try {
          var terms = {
            halfDay: ${halfDayHours ?? 0},
            fullDay: ${fullDayHours ?? 0},
            overTime: ${overTimeHours ?? 0}
          };
          
          var data = {
            start: ${timeIn != null ? '"$timeIn"' : 'null'},
            end: ${timeOut != null ? '"$timeOut"' : 'null'},
            timezone: "${eventTimezone ?? 'UTC'}",
            numberOfHours: ${numberOfHours ?? 'null'},
            travelDays: $travelDaysJson === 'null' ? null : JSON.parse(\`$travelDaysJson\`),
            isClient: $isClient,
            halfDay: ${halfDayHoursData ?? 0},
            fullDay: ${fullDayHours ?? 0},
          };
          
          var breaks = {
            firstBreak: ${firstBreak ?? 0},
            secondBreak: 0
          };
          
          // Call calcEstimate directly (returns single value)
          var result = module.exports.calcEstimate({
            terms: terms,
            appliedRate: $appliedRate,
            data: data,
            breaks: breaks,
            isHalfDay: $isHalfDay,
            isHourlyRate: $isHourlyRate
          });
          
          return JSON.stringify({
            totalEstimate: result || 0
          });
        } catch(e) {
          return JSON.stringify({
            totalEstimate: 0,
            error: e.toString()
          });
        }
      })()
    ''';

      // print(jsCall);

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        final Map<String, dynamic> resultMap =
            json.decode(jsResult.stringResult);

        if (resultMap.containsKey('error')) {
          // print('JS Calculation error: ${resultMap['error']}');
        }

        double total = (resultMap['totalEstimate'] ?? 0).toDouble();

        return {
          'totalEstimate': total,
        };
      }
    } catch (e) {
      // print('Error in calculateEstimateWithJSCalcEstimate: $e');
    }

    return {'totalEstimate': 0};
  }

  Map<String, double> getTravelDaysPay({
    required int? halfDayHours,
    required int? fullDayHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    TravelDayDetails? travelDays,
    bool isClient = false,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return {'totalTravelDay': 0};
    }

    try {
      // Convert travelDays to JSON string with proper escaping
      String travelDaysJson =
          travelDays != null ? jsonEncode(travelDays.toJson()) : 'null';

      // Escape backticks if any exist in the JSON
      travelDaysJson = travelDaysJson.replaceAll('`', '\\`');

      String jsCall = '''
      (function() {
        try {
          // Parse travelDays JSON or set to null
          var travelData = $travelDaysJson === 'null' ? null : JSON.parse(\`$travelDaysJson\`);
          
          // Call getTravelDaysPay - pass travelData directly as data parameter
          var result = module.exports.getTravelDaysPay({
            data: travelData,
            isClient: $isClient,
            fullDay: ${fullDayHours ?? 0},
            halfDay: ${halfDayHours ?? 0},
            appliedRate: $appliedRate
          });
          
          return JSON.stringify({
            totalTravelDay: result || 0
          });
        } catch(e) {
          return JSON.stringify({
            totalTravelDay: 0,
            error: e.toString()
          });
        }
      })()
    ''';

      // print(jsCall);

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        final Map<String, dynamic> resultMap =
            json.decode(jsResult.stringResult);

        if (resultMap.containsKey('error')) {
          // print('JS Calculation error: ${resultMap['error']}');
        }

        double total = (resultMap['totalTravelDay'] ?? 0).toDouble();

        return {
          'totalTravelDay': total,
        };
      }
    } catch (e) {
      // print('Error in getTravelDaysPay: $e');
    }

    return {'totalTravelDay': 0};
  }

  Map<String, double> calcEstimateCaliforniaSowJs({
    required int? halfDayHours,
    required int? halfDayHoursData,
    required int? fullDayHours,
    required int? overTimeHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    required bool isHalfDay,
    required bool isHourlyRate,
    required int? firstBreak,
    TravelDayDetails? travelDays,
    bool isClient = false,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return {'fullTimeEstimate': 0, 'overTimeEstimate': 0, 'totalEstimate': 0};
    }

    try {
      // Convert travelDays to JSON string with proper escaping
      String travelDaysJson =
          travelDays != null ? jsonEncode(travelDays.toJson()) : 'null';

      // Escape backticks if any exist in the JSON
      travelDaysJson = travelDaysJson.replaceAll('`', '\\`');

      String jsCall = '''
      (function() {
        try {
          var terms = {
            halfDay: $halfDayHours,
            fullDay: 8,
            overTime: 4
          };
          
          var data = {
            start: ${timeIn != null ? '"$timeIn"' : 'null'},
            end: ${timeOut != null ? '"$timeOut"' : 'null'},
            timezone: "${eventTimezone ?? 'UTC'}",
            numberOfHours: ${numberOfHours ?? 'null'},
            travelDays: $travelDaysJson === 'null' ? null : JSON.parse(\`$travelDaysJson\`),
            isClient: $isClient,
            halfDay: ${halfDayHoursData ?? 0},
            fullDay: ${fullDayHours ?? 0},
          };
          
          var breaks = {
            firstBreak: ${firstBreak ?? 0},
            secondBreak: 0
          };
          
          // Call calcEstimateCalifornia instead of calcEstimate
          var result = module.exports.calcEstimateCalifornia({
            terms: terms,
            appliedRate: $appliedRate,
            data: data,
            breaks: breaks,
            isHalfDay: $isHalfDay,
            isHourlyRate: $isHourlyRate
          });
          
          // California estimate returns a single value, not an object
          return JSON.stringify({
            fullTimeEstimate: 0,
            overTimeEstimate: 0,
            totalEstimate: result || 0
          });
        } catch(e) {
          return JSON.stringify({
            fullTimeEstimate: 0,
            overTimeEstimate: 0,
            totalEstimate: 0,
            error: e.toString()
          });
        }
      })()
    ''';

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        final Map<String, dynamic> resultMap =
            json.decode(jsResult.stringResult);

        if (resultMap.containsKey('error')) {
          // print('JS California Calculation error: ${resultMap['error']}');
        }

        double total = (resultMap['totalEstimate'] ?? 0).toDouble();

        return {
          'fullTimeEstimate': 0,
          'overTimeEstimate': 0,
          'totalEstimate': total,
        };
      }
    } catch (e) {
      // print('Error in calculateCaliforniaEstimateWithJS: $e');
    }

    return {'fullTimeEstimate': 0, 'overTimeEstimate': 0, 'totalEstimate': 0};
  }

  bool hasOtForCaliforniaEstimate({
    required int? halfDayHours,
    required int? fullDayHours,
    required int? overTimeHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    required bool isHalfDay,
    required bool isHourlyRate,
    required int? firstBreak,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return false;
    }

    try {
      String jsCall = '''
      (function() {
        try {
          var terms = {
            halfDay: $halfDayHours,
            fullDay: 8,
            overTime: 4
          };
          
          var data = {
            start: ${timeIn != null ? '"$timeIn"' : 'null'},
            end: ${timeOut != null ? '"$timeOut"' : 'null'},
            timezone: "${eventTimezone ?? 'UTC'}",
            numberOfHours: ${numberOfHours ?? 'null'}
          };
          
          var breaks = {
            firstBreak: ${firstBreak ?? 0},
            secondBreak: 0
          };
          
          var result = module.exports.hasOtForCaliforniaEstimate({
            terms: terms,
            appliedRate: $appliedRate,
            data: data,
            breaks: breaks,
            isHalfDay: $isHalfDay,
            isHourlyRate: $isHourlyRate
          });
          
          // Return as string for consistent parsing
          return String(result);
        } catch(e) {
          return "false";
        }
      })()
    ''';

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        // Parse the string result to boolean
        final resultString = jsResult.stringResult.toLowerCase().trim();
        return resultString == 'true';
      }
    } catch (e) {
      // print('Error in hasOtForCaliforniaEstimate: $e');
    }

    return false;
  }

  Map<String, dynamic> calcEstimateForPO({
    required dynamic halfDayHours,
    required dynamic halfDayHoursData,
    required dynamic fullDayHours,
    required dynamic overTimeHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    required bool isHalfDay,
    required bool isHourlyRate,
    required int firstBreak,
    required int secondBreak, // Add this parameter
    String? givenOt,
    String? givenDt,
    String? givenMOt,
    TravelDayDetails? travelDays,
    bool isClient = false,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return {
        'estimate': 0.0,
        'totalHours': 0.0,
        'overT': 0.0,
        'ftHours': 0.0,
        'otHours': 0.0,
        'dtHours': 0.0,
      };
    }

    try {
      // Convert travelDays to JSON string with proper escaping
      String travelDaysJson =
          travelDays != null ? jsonEncode(travelDays.toJson()) : 'null';

      // Escape backticks if any exist in the JSON
      travelDaysJson = travelDaysJson.replaceAll('`', '\\`');

      String jsCall = '''
      (function() {
        try {
          var terms = {
            halfDay: ${halfDayHours ?? 0},
            fullDay: ${fullDayHours ?? 0},
            overTime: ${overTimeHours ?? 0}
          };
          
          var data = {
            start: ${timeIn != null ? '"$timeIn"' : 'null'},
            end: ${timeOut != null ? '"$timeOut"' : 'null'},
            timezone: "${eventTimezone ?? 'UTC'}",
            numberOfHours: ${numberOfHours ?? 'null'},
            travelDays: $travelDaysJson === 'null' ? null : JSON.parse(\`$travelDaysJson\`),
            isClient: $isClient,
            halfDay: ${halfDayHoursData ?? 0},
            fullDay: ${fullDayHours ?? 0},
          };
          
          var breaks = {
            firstBreak: $firstBreak,
            secondBreak: $secondBreak  // Now using the passed parameter
          };
          
          var givenOtAndDt = {
            givenOt: ${givenOt != null ? '"$givenOt"' : 'null'},
            givenDt: ${givenDt != null ? '"$givenDt"' : 'null'},
            givenMOt: ${givenMOt != null ? '"$givenMOt"' : 'null'}
          };
          
          var result = module.exports.calcEstimateForPO({
            terms: terms,
            appliedRate: $appliedRate,
            data: data,
            breaks: breaks,
            givenOtAndDt: givenOtAndDt,
            isHalfDay: $isHalfDay,
            isHourlyRate: $isHourlyRate
          });
          
          return JSON.stringify({
            estimate: result.estimate || 0,
            totalHours: result.totalHours || 0,
            overT: result.overT || 0,
            ftHours: result.ftHours || 0,
            otHours: result.otHours || 0,
            dtHours: result.dtHours || 0,
            travelAmount: result.travelAmount || 0
          });
        } catch(e) {
          return JSON.stringify({
            estimate: 0,
            totalHours: 0,
            overT: 0,
            ftHours: 0,
            otHours: 0,
            dtHours: 0,
            error: e.toString()
          });
        }
      })()
      ''';

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        final Map<String, dynamic> resultMap =
            json.decode(jsResult.stringResult);

        if (resultMap.containsKey('error')) {
          log('JS PO Calculation error: ${resultMap['error']}');
        }

        return {
          'estimate': (resultMap['estimate'] ?? 0).toDouble(),
          'totalHours': (resultMap['totalHours'] ?? 0).toDouble(),
          'overT': (resultMap['overT'] ?? 0).toDouble(),
          'ftHours': (resultMap['ftHours'] ?? 0).toDouble(),
          'otHours': (resultMap['otHours'] ?? 0).toDouble(),
          'dtHours': (resultMap['dtHours'] ?? 0).toDouble(),
          'travelAmount': (resultMap['travelAmount'] ?? 0).toDouble(),
        };
      }
    } catch (e) {
      log('Error in calcEstimateForPO: $e');
    }

    return {
      'estimate': 0.0,
      'totalHours': 0.0,
      'overT': 0.0,
      'ftHours': 0.0,
      'otHours': 0.0,
      'dtHours': 0.0,
    };
  }

  Map<String, dynamic> calcEstimateForCaliforniaPO({
    required num halfDayHours,
    required num halfDayHoursData,
    required num fullDayHours,
    required num overTimeHours,
    required double appliedRate,
    required String? timeIn,
    required String? timeOut,
    required String? eventTimezone,
    required double? numberOfHours,
    required bool isHalfDay,
    required bool isHourlyRate,
    required bool isFullDayPos,
    required int firstBreak,
    required int secondBreak, // Add this parameter
    String? givenOt,
    String? givenDt,
    String? givenMOt,
    TravelDayDetails? travelDays,
    bool isClient = false,
  }) {
    if (!_isJsLoaded || _jsRuntime == null) {
      return {
        'estimate': 0.0,
        'totalHours': 0.0,
        'overT': 0.0,
        'ftHours': 0.0,
        'otHours': 0.0,
        'dtHours': 0.0,
      };
    }

    try {
      // Convert travelDays to JSON string with proper escaping
      String travelDaysJson =
          travelDays != null ? jsonEncode(travelDays.toJson()) : 'null';

      // Escape backticks if any exist in the JSON
      travelDaysJson = travelDaysJson.replaceAll('`', '\\`');

      String jsCall = '''
      (function() {
        try {
          var terms = {
            halfDay: $halfDayHours,
            fullDay: $fullDayHours,
            overTime: $overTimeHours
          };
          
          var data = {
            start: ${timeIn != null ? '"$timeIn"' : 'null'},
            end: ${timeOut != null ? '"$timeOut"' : 'null'},
            timezone: "${eventTimezone ?? 'UTC'}",
            numberOfHours: ${numberOfHours ?? 'null'},
            travelDays: $travelDaysJson === 'null' ? null : JSON.parse(\`$travelDaysJson\`),
            isClient: $isClient,
            halfDay: ${halfDayHoursData ?? 0},
            fullDay: ${fullDayHours ?? 0},
          };
          
          var breaks = {
            firstBreak: $firstBreak,
            secondBreak: $secondBreak  // Now using the passed parameter
          };
          
          var givenOtAndDt = {
            givenOt: ${givenOt != null ? '"$givenOt"' : 'null'},
            givenDt: ${givenDt != null ? '"$givenDt"' : 'null'},
            givenMOt: ${givenMOt != null ? '"$givenMOt"' : 'null'}
          };
          
          var result = module.exports.calcEstimateForCaliforniaPO({
            terms: terms,
            appliedRate: $appliedRate,
            data: data,
            breaks: breaks,
            givenOtAndDt: givenOtAndDt,
            isHalfDay: $isHalfDay,
            isHourlyRate: $isHourlyRate,
            isFullDayPos: $isFullDayPos
          });
          
          return JSON.stringify({
            estimate: result.estimate || 0,
            totalHours: result.totalHours || 0,
            overT: result.overT || 0,
            ftHours: result.ftHours || 0,
            otHours: result.otHours || 0,
            dtHours: result.dtHours || 0
          });
        } catch(e) {
          return JSON.stringify({
            estimate: 0,
            totalHours: 0,
            overT: 0,
            ftHours: 0,
            otHours: 0,
            dtHours: 0,
            error: e.toString()
          });
        }
      })()
      ''';

      final jsResult = _jsRuntime!.evaluate(jsCall);

      if (!jsResult.isError) {
        final Map<String, dynamic> resultMap =
            json.decode(jsResult.stringResult);

        if (resultMap.containsKey('error')) {
          log('JS California PO Calculation error: ${resultMap['error']}');
        }

        return {
          'estimate': (resultMap['estimate'] ?? 0).toDouble(),
          'totalHours': (resultMap['totalHours'] ?? 0).toDouble(),
          'overT': (resultMap['overT'] ?? 0).toDouble(),
          'ftHours': (resultMap['ftHours'] ?? 0).toDouble(),
          'otHours': (resultMap['otHours'] ?? 0).toDouble(),
          'dtHours': (resultMap['dtHours'] ?? 0).toDouble(),
          'travelAmount': (resultMap['travelAmount'] ?? 0).toDouble(),
        };
      }
    } catch (e) {
      log('Error in calcEstimateForCaliforniaPO: $e');
    }

    return {
      'estimate': 0.0,
      'totalHours': 0.0,
      'overT': 0.0,
      'ftHours': 0.0,
      'otHours': 0.0,
      'dtHours': 0.0,
    };
  }
}
