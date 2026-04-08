from telethon.tl.types import PeerChannel

async def fetchMessages(client, groupID, limit=10, full=False):
    groupEntity = await client.get_entity(PeerChannel(int(groupID)))
    messages = await client.get_messages(groupEntity, limit=limit)

    messagesDict = {}

    for message in messages:
        messagesDict[message.id] = message.message

    if full and limit == 1:
        return messages
    else:
        return messagesDict