import handlerFunctions as hF
import getFunctions as gF
import time

async def checkEdit(socket, minutes):
    messages = await gF.getLastMessages()
    messageData = []
    
    for group in messages:
        for message in messages[group]:
            messageData.append(message)
    
    lastMesage = max(messageData, key=lambda msg: msg.date)
    messageID = lastMesage.id
    groupID = f"-100{lastMesage.peer_id.channel_id}"
    seconds = minutes * 60

    for second in range(seconds):
        message = await gF.getSpecificMessage(messageID)

        if message.edit_date != 'None':
            hF.handleNewMessage(socket, lastMesage, groupID)
        
        time.sleep(1)