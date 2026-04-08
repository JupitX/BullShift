from assets.config.config import TRADAMAXCRYPTOID, TRADAMAXFOREXID, TRADAMAXOROID, PEMKEY, TESTGROUPID
import clientFunctions as cF
import fetchFunctions as fF
import itertools
import re

async def getMessageData(gid, message):
    actionList = ['BUY', 'SELL']
    currencies = ['EUR', 'USD', 'NZD', 'BRL', 'CLP', 'COP', 'HKD', 'IDR', 'KRW', 'SGD', 'THB', 'TWD', 'USC', 'USC.c', 'ZAR', 'XAG', 'AUD', 'EUB', '10Y', '2Y', '30Y', '5Y', 'RIBOR3M', 'Long', 'Gilt', 'US', 'Note10Y', 'ADA', 'JPY', 'ALG', 'ATM', 'AVA', 'AXS', 'BAT', 'BCH', 'BNB', 'PTC', 'ETH', 'CRV', 'DOG', 'DOT', 'EOS', 'ETC', 'LTC', 'FIL', 'GRT', 'INC', 'IOT', 'LNK', 'LRC', 'LTC', 'MKR', 'MEO', 'NER', 'ONE', 'SAN', 'SHB', 'SOL', 'SUS', 'TRX', 'UNI', 'USDT', 'XML', 'XRP', 'XTZ', 'ZEC', 'CAD', 'CNH', 'CHF', 'CZK', 'DKK', 'HUF', 'NOK', 'PLN', 'SEK', 'TRY', 'GBP', 'INR', 'MXN', 'XAU', 'ARK', 'B', 'BIT', 'O', 'C', 'GBT', 'IBI', 'T', 'COPPER', '-C.', 'Cocoa', 'Coffee', 'Cotton', 'GAS', 'GASOIL', 'NG', 'OJ', 'Soybean', 'Sugar', 'Wheat', 'XPD', 'XPT', 'AALG', 'AAPL', 'ABBVIE', 'ABNB', 'ALIBABA', 'AMAT', 'AMAZON', 'AT&T', 'AVGO', 'AXP', 'BAC', 'BAIDU', 'BNTX', 'BOEING', 'BUD', 'CAT', 'CISCO', 'CITI', 'CMCSA', 'COIN', 'CRM', 'CVX', 'DISNEY', 'EXXON', 'GOOG', 'GS', 'HD', 'HON', 'HOOD', 'HSBCn', 'IBM', 'INTEL', 'JD', 'JNJ','JPM', 'KO','LI', 'LMT', 'LULU', 'MA', 'MCD', 'META', 'MMM', 'MRNA', 'MSFT', 'NFLX', 'NIO', 'NKE', 'NTES', 'NVIDIA', 'NVS', 'ORCL', 'PEP', 'PFIZER', 'PG', 'PM','PYPL', 'SBUX', 'SE', 'SHOP', 'SNOW', 'SPCE', 'SPOT', 'SQ', 'TCOM', 'TOYOTA', 'TRMB', 'TSLA', 'TSM', 'U', 'UBER', 'UL','UNH', 'VISA','VZ', 'WFC', 'WMT', 'XPEV', 'ZM', '.', 'BVSPX', 'CHINA50', 'CHINA50ft', 'DJ30', 'DJ30ft', 'ES35', 'EU50', 'FRA40', 'FRA40ft', 'GER40', 'GER40ft', 'HK50', 'HK50ft', 'HKTECH', 'NAS100', 'NAS100ft', 'SA40', 'SGP20', 'SP500ft', 'SPI200', 'TWINDEX', 'UK100', 'UK100ft', 'US2000', 'USDX', 'VIX', 'JPN225ft', 'Nikkei225', '-S', 'CL', '-OIL', 'UKO', 'USDft', 'USO']
    currencyList = [''.join(combination) for combination in itertools.product(currencies, repeat=2)]

    regexTMF = {
        'TP' : r'^.{1}Take\s?profit\s[1-3]\s(?:at|=)?\s?(at\\xa0)?\s?([0-9]*[.])?[0-9]+',
        'SL' : r'^.{1}Stop(?:\s|-)?loss[\u00A0]?[\u00A0]?\s?(?:at|=|:)?\s?[\u00A0]?[\u00A0]?\s?([0-9]+(\.[0-9]+)?)$',
        'ACT' : r'^(?:' + '|'.join(currencyList) + r')\s(?:' + '|'.join(actionList) + r')\sEntry\s(at)?\s?([0-9]*[.])?[0-9]+'
    }

    regexTMC = {
        'TP' : r'^.{1}\stp[1-3]\s:\s([0-9]*[.])?[0-9]+',
        'SL' : r'^.{1}\ssl\s:\s([0-9]*[.])?[0-9]+',
        'ACT' : r'^(\*\*)?(?:' + '|'.join(actionList) + r')\s(?:' + '|'.join(currencyList) + r')\s',
        'ENT' : r'^(\s)?Entry\sprice\s(\*\*)?([0-9]*[.])?[0-9]+(\*\*)?'
    }

    regexTMO = {
        'TP' : r'^.{1}\stp[1-3]\s:\s(\*\*)?([0-9]*[.])?[0-9]+(\*\*)?',
        'SL' : r'^.{1}\ssl\s:\s([0-9]*[.])?[0-9]+',
        'ACT' : r'^(\*\*)?(?:' + '|'.join(actionList) + r')\s(?:' + '|'.join(currencyList) + r')\s',
        'ENT' : r'^(\s)?Entry\sprice\s(\*\*)?([0-9]*[.])?[0-9]+(\*\*)?'
    }

    regexTST = {
        'TP' : r'^.{1}\stp[1-3]\s:\s(\*\*)?([0-9]*[.])?[0-9]+(\*\*)?',
        'SL' : r'^.{1}\ssl\s:\s([0-9]*[.])?[0-9]+',
        'ACT' : r'^(\*\*)?(?:' + '|'.join(actionList) + r')\s(?:' + '|'.join(currencyList) + r')\s',
        'ENT' : r'^(\s)?Entry\sprice\s(\*\*)?([0-9]*[.])?[0-9]+(\*\*)?'
    }

    if gid == TRADAMAXFOREXID:
        regexes = regexTMF
    elif gid == TRADAMAXCRYPTOID:
        regexes = regexTMC
    elif gid == TRADAMAXOROID:
        regexes = regexTMO
    else:
        regexes = regexTST

    tpList = []
    slList = []
    actList = []
    entList = []

    for line in message:
        for regex in regexes:
            if re.match(regexes[regex], line, re.IGNORECASE):
                match regex:
                    case 'TP':
                        tpList.append(line)
                    case 'SL':
                        slList.append(line)
                    case 'ACT':
                        actList.append(line)
                    case 'ENT':
                        entList.append(line)


    if len(tpList) > 0 or len(slList) > 0 or len(actList) > 0 or len(entList):
        return actList, tpList, slList, entList
    else:
        return False, False, False, False

async def getLastMessages():
    groups = {
        'FOREX': TRADAMAXFOREXID,
        'CRYPTO': TRADAMAXCRYPTOID,
        'ORO': TRADAMAXOROID,
        'TEST': TESTGROUPID,
        #'VIP': VIPID
    }

    client = await cF.createClient()
    messages = {}

    for group in groups:
        message = await fF.fetchMessages(client, groups[group], 1, True)
        messages[group] = message

    return messages

async def getSpecificMessage(id):
    groups = {
        'FOREX': TRADAMAXFOREXID,
        'CRYPTO': TRADAMAXCRYPTOID,
        'ORO': TRADAMAXOROID,
        'TEST': TESTGROUPID,
        #'VIP': VIPID
    }

    client = await cF.createClient()

    for group in groups:
        messages = await fF.fetchMessages(client, groups[group], 50)

        for message in messages:
            if message.id == id:
                return message
    
    return False