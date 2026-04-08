import functions.virtualbox.generateFunctions as gnF
import functions.code.getFunctions as gtF
import subprocess
import sys
import os

username, password, server = gtF.getAccountData()
configContent = gnF.generateConfigTemplate(username, password, server)
gnF.generateConfig(username, configContent)

psScriptFilename = "config.ps1"
psScriptDirectory = os.path.abspath(os.path.join(os.path.dirname(__file__), "assets", "config"))
psScriptPath = os.path.join(psScriptDirectory, psScriptFilename)
psScriptCommand = f"powershell.exe -ExecutionPolicy RemoteSigned -file {psScriptPath} -username {username}"

psScript = subprocess.Popen(psScriptCommand, stdout=sys.stdout)
psScript.communicate()