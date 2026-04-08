from assets.config.config import TRADAMAXFOREXID, TRADAMAXCRYPTOID, TRADAMAXOROID, TESTGROUPID, VIPID
import functions.socket.sendFunctions as sF
import parseFunctions as pF

async def handleNewMessage(socket, event, gid):
    groups = {
        'FOREX': TRADAMAXFOREXID,
        'CRYPTO': TRADAMAXCRYPTOID,
        'ORO': TRADAMAXOROID,
        'TEST': TESTGROUPID,
        #'VIP': VIPID
    }
        
    messageID = event.id
    messageContent = event.message.message
    groupName = next((name for name, id in groups.items() if id == gid), None)

    messageDict = {}
    messageDict[messageID] = messageContent

    print(f"[!] Message received on group {groupName} : {messageContent}")

    tradeMessage = await pF.parseMessages(gid, messageContent)

    if not (False in tradeMessage):
        try:
            msgAction = tradeMessage[0]
            msgTPList = tradeMessage[1]
            msgSL = tradeMessage[2]
            #msgEnt = tradeMessage[3]

            action = await pF.parseAction(gid, msgAction)
            currency = await pF.parseCurrency(gid, msgAction)
            tps = await pF.parseTP(msgTPList)
            sl = await pF.parseSL(msgSL)
            #ent = await pF.parseEntrance(msgEnt)

            socketMessage = f"{action} {currency} {' '.join(tps)} {sl}"

            print()
            print()
            print(f"[+] Operation detected: {socketMessage}")
            print()
            print()

            sF.sendAction(socket, socketMessage)
        except Exception as e:
            print()
            print()
            print(f"[-] Unexpected error: {e}")