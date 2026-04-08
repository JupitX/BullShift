from assets.config.config import TRADAMAXCRYPTOID, TRADAMAXFOREXID, TRADAMAXOROID, TESTGROUPID
import getFunctions as gF
import re

async def parseMessages(gid, fullMessage):
    dirtyMessage = re.sub(' +', ' ', fullMessage)
    filteredMessage = dirtyMessage.splitlines()
    message = list(filter(None, filteredMessage))

    actionList, takeProfitList, stopLossList, entrance = await gF.getMessageData(gid, message)

    return actionList, takeProfitList, stopLossList, entrance
    
async def parseAction(gid, actionLine):
    lineData = actionLine[0].split()

    if gid == TRADAMAXFOREXID:
        action = lineData[1]
    elif gid == TRADAMAXCRYPTOID:
        action = lineData[0]
        action = action.replace("**", "")
    elif gid == TRADAMAXOROID:
        action = lineData[0]
        action = action.replace("**", "")
    elif gid == TESTGROUPID:
        action = lineData[0]
        action = action.replace("**", "")
    
    return action

async def parseCurrency(gid, currencyLine):
    lineData = currencyLine[0].split()

    if gid == TRADAMAXFOREXID:
        currency = lineData[0]
    elif gid == TRADAMAXCRYPTOID:
        currency = lineData[-1]
    elif gid == TRADAMAXOROID:
        currency = lineData[-1]
    elif gid == TESTGROUPID:
        currency = lineData[-1]
    
    return currency

async def parseTP(tpList, limit = None):
    if (limit == None) or (limit > len(tpList)):
        limit = len(tpList)

    tps = []

    usedTP = tpList[:limit]

    for tpLine in usedTP:
        tp = tpLine.split()[-1]
        tp = tp.replace("*", "")

        tps.append(tp)
    
    return tps

async def parseSL(slLine):
    sl = slLine[0].split()[-1]
    sl = sl.replace("*", "")

    return sl

async def parseEntrance(entranceLine):
    entrance = entranceLine[0].split()[-1]
    entrance = entrance.replace("*", "")

    return entrance