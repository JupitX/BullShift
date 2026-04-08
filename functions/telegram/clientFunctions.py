from assets.config.config import SESSIONNAME, APIID, APIHASH, PHONENUMBER
from telethon import TelegramClient

async def createClient():
    client = TelegramClient(SESSIONNAME, APIID, APIHASH)
    await client.start(PHONENUMBER)

    return client

async def disconnectClient(client):
    await client.disconnect()