import functions.telegram.checkFunctions as cF

def listenSocket(sock):
    try:
        errors = ["[-] Error: Currency not found", "[-] Error: TP is not valid", "[-] Error: SL is not valid", "[-] Error: SL is higher than TP", "[-] Bad currency, TP, or SL", "[-] Unrecognized action"]

        while True:
            data = sock.recv(1024)
            serverMessage = data.decode('utf-8')

            if not data:
                print(f"\n< [-] Connection closed by the server")
                break
            elif any(err in serverMessage for err in errors):
                cF.checkEdit(sock, 1)

            print(f"\n< {serverMessage}\r\n")
    except Exception as e:
        print(f"> [-] Error while receiving data: {e}")