def getAccountData():
    try:
        username = input("Enter the username ID: ")

        userID = int(username)
        password = input("Enter the password: ")
        server = input("Enter the server: ")

        return userID, password, server

    except ValueError:
        print("[!] Username must be only numbers\n")
        return getAccountData()
    
    except Exception as e:
        print(f"[-] Unexpected error: {e}")