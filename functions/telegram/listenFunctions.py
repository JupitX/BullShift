from assets.config.config import TRADAMAXFOREXID, TRADAMAXCRYPTOID, TRADAMAXOROID, TESTGROUPID, VIPID
import handlerFunctions as hF
import clientFunctions as cF
from telethon import events

async def listenTelegram(socket):
    groups = {
        'FOREX': TRADAMAXFOREXID,
        'CRYPTO': TRADAMAXCRYPTOID,
        'ORO': TRADAMAXOROID,
        'TEST': TESTGROUPID,
        #'VIP': VIPID
    }

    client = await cF.createClient()
    print()

    for group in groups:
        def createhandler(id):
            async def handler(event):
                await hF.handleNewMessage(socket, event, id)
            
            return handler
        
        client.add_event_handler(createhandler(groups[group]), events.NewMessage(chats=groups[group]))
        print(f"[+] Listening on group: {group}")

    print()
    await client.run_until_disconnected()