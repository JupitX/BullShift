from assets.config.config import TRADAMAXCRYPTOID, TRADAMAXFOREXID, TRADAMAXOROID
import functions.telegram.parseFunctions as parse

async def printMessages(groupid, client, limit):
    messages = await client.get_messages(groupid, limit)
    for message in messages:
        actionList, takeProfitList, stopLossList, entrance = await parse.parseMessages(groupid, message.text)

        if actionList and takeProfitList and stopLossList:
            action = await parse.parseAction(groupid, actionList)
            currency = await parse.parseCurrency(groupid, actionList)
            tp = await parse.parseTP(takeProfitList, 1)
            sl = await parse.parseSL(stopLossList)

            if groupid == TRADAMAXCRYPTOID:
                ent = await parse.parseEntrance(entrance)
            elif groupid == TRADAMAXFOREXID:
                ent = await parse.parseEntrance(actionList)
            elif groupid == TRADAMAXOROID:
                ent = await parse.parseEntrance(entrance)

            print(f"----------------------")
            print(f"Action: {action}")
            print(f"Currency: {currency}")
            print(f"TP: {tp}")
            print(f"SL: {sl}")
            print(f"Entrance: {ent}")
            print(f"----------------------")
            print()
            print()