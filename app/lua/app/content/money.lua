-- The market's money by the parent's city (owner 2026-12-18): the price as the country writes it.
-- format by currency (the font has € $ £ ¥; other currencies their code), then each code's cities (content/places.lua)
local FORMAT = { PLN = '%d ZŁ', EUR = '%d €', GBP = '£%d', USD = '$%d', CAD = '$%d', AUD = '$%d', NZD = '$%d', SGD = '$%d',
  MXN = '$%d', JPY = '¥%d', CNY = '¥%d', CHF = '%d FR', CZK = '%d KČ', HUF = '%d FT', SEK = '%d KR', NOK = '%d KR',
  DKK = '%d KR', ISK = '%d KR', RON = '%d LEI', MDL = '%d LEI' }
local CITIES = {
  PLN = 'warsaw', EUR = 'amsterdam andorra athens berlin bratislava brussels dublin helsinki lisbon ljubljana luxembourg madrid monaco nicosia paris podgorica pristina riga rome san_marino sofia tallinn valletta vatican vienna vilnius zagreb',
  GBP = 'london', CHF = 'bern vaduz', CZK = 'prague', HUF = 'budapest', RON = 'bucharest', MDL = 'chisinau', DKK = 'copenhagen',
  NOK = 'oslo', SEK = 'stockholm', ISK = 'reykjavik', RSD = 'belgrade', BYN = 'minsk', RUB = 'moscow irkutsk novosibirsk vladivostok yekaterinburg',
  BAM = 'sarajevo', MKD = 'skopje', ALL = 'tirana', UAH = 'kyiv',
  AED = 'abu_dhabi', JOD = 'amman', TRY = 'ankara', TMT = 'ashgabat', KZT = 'astana', IQD = 'baghdad', AZN = 'baku', BND = 'bandar_seri_begawan',
  THB = 'bangkok', CNY = 'beijing', LBP = 'beirut', KGS = 'bishkek', LKR = 'colombo', SYP = 'damascus', BDT = 'dhaka', QAR = 'doha',
  TJS = 'dushanbe', VND = 'hanoi', PKR = 'islamabad', IDR = 'jakarta jayapura makassar', ILS = 'jerusalem ramallah', AFN = 'kabul',
  NPR = 'kathmandu', MYR = 'kuala_lumpur', KWD = 'kuwait', MVR = 'male', BHD = 'manama', PHP = 'manila', OMR = 'muscat', MMK = 'naypyidaw',
  INR = 'delhi', KHR = 'phnom_penh', KPW = 'pyongyang', SAR = 'riyadh', YER = 'sanaa', KRW = 'seoul', SGD = 'singapore', TWD = 'taipei',
  UZS = 'tashkent', GEL = 'tbilisi', IRR = 'tehran', BTN = 'thimphu', JPY = 'tokyo', MNT = 'ulaanbaatar', LAK = 'vientiane', AMD = 'yerevan',
  NGN = 'abuja', GHS = 'accra', ETB = 'addis_ababa', DZD = 'algiers', MGA = 'antananarivo', ERN = 'asmara',
  XOF = 'bamako bissau dakar lome niamey ouagadougou porto_novo yamoussoukro', XAF = 'bangui brazzaville libreville malabo ndjamena yaounde',
  GMD = 'banjul', EGP = 'cairo', GNF = 'conakry', DJF = 'djibouti', TZS = 'dodoma', SLE = 'freetown', BWP = 'gaborone', BIF = 'gitega',
  ZWG = 'harare', SSP = 'juba', UGX = 'kampala', SDG = 'khartoum', RWF = 'kigali', CDF = 'kinshasa lubumbashi', MWK = 'lilongwe',
  AOA = 'luanda', ZMW = 'lusaka', MZN = 'maputo', LSL = 'maseru', SZL = 'mbabane', SOS = 'mogadishu', LRD = 'monrovia', KMF = 'moroni',
  KES = 'nairobi', MRU = 'nouakchott', MUR = 'port_louis', CVE = 'praia', ZAR = 'pretoria', MAD = 'rabat', STN = 'sao_tome',
  LYD = 'tripoli', TND = 'tunis', SCR = 'victoria', NAD = 'windhoek',
  USD = 'anchorage chicago denver honolulu los_angeles new_york phoenix washington panama san_salvador quito dili majuro ngerulmud palikir',
  XCD = 'basseterre castries kingstown roseau st_georges st_johns', BZD = 'belmopan', BBD = 'bridgetown', CAD = 'calgary halifax ottawa vancouver winnipeg',
  MXN = 'cancun mexico tijuana', GTQ = 'guatemala', CUP = 'havana', JMD = 'kingston', NIO = 'managua', BSD = 'nassau', TTD = 'port_of_spain',
  HTG = 'port_au_prince', CRC = 'san_jose', DOP = 'santo_domingo', HNL = 'tegucigalpa',
  PYG = 'asuncion', COP = 'bogota', BRL = 'brasilia manaus', ARS = 'buenos_aires', VES = 'caracas', GYD = 'georgetown', PEN = 'lima',
  UYU = 'montevideo', SRD = 'paramaribo', CLP = 'santiago', BOB = 'sucre',
  AUD = 'adelaide brisbane canberra darwin perth funafuti tarawa yaren', WST = 'apia', SBD = 'honiara', TOP = 'nukualofa',
  PGK = 'port_moresby', VUV = 'port_vila', FJD = 'suva', NZD = 'wellington',
}
local M = {}
for code, list in pairs(CITIES) do for id in list:gmatch('%S+') do M[id] = FORMAT[code] or '%d ' .. code end end
return M
