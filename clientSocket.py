import functions.telegram.threadsFunctions as tH
import functions.socket.handlerFunctions as hF
import functions.socket.listenFunctions as lF
import functions.socket.sendFunctions as sF
import threading
import socket
import signal


def main():
    host = "127.0.0.1"
    port = 8765

    try:
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            sock.connect((host, port))
            signal.signal(signal.SIGINT, hF.exitHandler)
            print(f"> [+] Successfully connected to {host}:{port}")

            listenTelegrThread = threading.Thread(target=tH.telegramThreads, args=(sock,))
            listenTelegrThread.start()

            listenSocketThread = threading.Thread(target=lF.listenSocket, args=(sock,))
            sendDThread = threading.Thread(target=sF.sendData, args=(sock,))

            listenSocketThread.start()
            sendDThread.start()

            listenSocketThread.join()
            listenTelegrThread.join()
            sendDThread.join()

    except ConnectionRefusedError:
        print(f"> [-] Connection to {host}:{port} refused")
        listenTelegrThread = threading.Thread(target=tH.telegramThreads, args=(sock,))
        sendDThread = threading.Thread(target=sF.sendData, args=(sock,))

        listenTelegrThread.start()
        sendDThread.start()

        listenTelegrThread.join()
        sendDThread.join()
    except Exception as e:
        print(f"> [-] An error ocurred: {e}")

if __name__ == '__main__':
    main()