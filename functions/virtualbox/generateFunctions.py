import os

def generateConfigTemplate(username, password, server):
    fileTemplate = f"; General\n"
    fileTemplate += f"\n"
    fileTemplate += f"Profile=trader\n"
    fileTemplate += f"MarketWatch=forex.set\n"
    fileTemplate += f"Login={username}\n"
    fileTemplate += f"Password={password}\n"
    fileTemplate += f"Server={server}\n"
    fileTemplate += f"AutoConfiguration=true\n"
    fileTemplate += f"EnableNews=true\n"
    fileTemplate += f"\n"
    fileTemplate += f"; EAs\n"
    fileTemplate += f"\n"
    fileTemplate += f"ExpertsEnable=true\n"
    fileTemplate += f"ExpertsDllImport=true\n"
    fileTemplate += f"ExpertsExpImport=true\n"
    fileTemplate += f"ExpertsTrades=true\n"
    fileTemplate += f"\n"
    fileTemplate += f"; Charts & EA execution\n"
    fileTemplate += f"\n"
    fileTemplate += f"Symbol=EURUSD\n"
    fileTemplate += f"Period=H4\n"
    fileTemplate += f"Template=Popular.tpl\n"
    fileTemplate += f"Expert=socket\n"

    return fileTemplate

def generateConfig(id, config):
    filename = f"{id}.ini"

    accountsPath = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets", "accounts"))
    configPath = os.path.join(accountsPath, filename)

    if not (os.path.exists(accountsPath)):
        print(f"[!] Accounts folder created in: {accountsPath}")
        os.mkdir(accountsPath)
    
    configFile = open(configPath, "w")
    configFile.write(config)
    configFile.close()

    print(f"[+] Config generated for user: {id}")
    print(f"[+] Config saved in: {configPath}")
