from assets.config.config import KEY
import time

def sendAction(sock, action):
    try:
        msgAction = action
        action = action + " " + KEY + "\r\n"
        sock.sendall(action.encode('utf-8'))
        print(f"> [+] Sent: {msgAction}\n")
        # Send Telegram log
    except Exception as e:
        print(f"> [-] Unexpected error: {e}\n")

def sendData(sock):
    time.sleep(0.5)
    try:
        while True:
            data = input("> ")

            if data.lower() == 'exit':
                print("> [!] Exiting...")
                break

            data = data + "\r\n"
            sock.sendall(data.encode('utf-8'))
            print(f"> [+] Sent: {data}")
    except Exception as e:
        print(f"> [-] Error while sending data: {e}")