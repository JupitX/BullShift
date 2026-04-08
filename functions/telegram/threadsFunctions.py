import listenFunctions as lF
import asyncio

def telegramThreads(socket):
    asyncio.run(lF.listenTelegram(socket))