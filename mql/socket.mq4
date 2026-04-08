#property strict

#define SOCKET_LIBRARY_USE_EVENTS
//#include <socketLibrary.mqh>
#include "socketLibrary.mqh"

input ushort LPORT = 8765;

#define TIMER 1000

ServerSocket *socket = NULL;
ClientSocket *clients[];

bool timer = false;

void OnInit() {
   if (socket) {
      Print("[!] Reloading EA with existing server socket");
   } else {
      socket = new ServerSocket(LPORT, false);
      if (socket.Created()) {
         Print("[+] Server socket created");
         Print("[!] Account: ", AccountName());
         timer = EventSetMillisecondTimer(TIMER);
      } else {
         Print("[-] Server socket FAILED - is the port already in use?");
      }
   }
}

void OnDeinit(const int reason) {
   switch (reason) {
      case REASON_CHARTCHANGE:
         break;
         
      default:
         timer = false;
         
         for (int client = 0; client < ArraySize(clients); client++) {
            delete clients[client];
         }
         ArrayResize(clients, 0);
      
         delete socket;
         socket = NULL;
         Print("[+] Server socket terminated");
         break;
   }
}

void OnTimer() {
   AcceptNewConnections();

   for (int client = ArraySize(clients) - 1; client >= 0; client--) {
      HandleSocketIncomingData(client);
   }
}

void AcceptNewConnections() {
   ClientSocket *newClient = NULL;
   do {
      newClient = socket.Accept();
      if (newClient != NULL) {
         int clientSize = ArraySize(clients);
         ArrayResize(clients, clientSize + 1);
         clients[clientSize] = newClient;
         Print("[!] New client connection");
      }
   } while (newClient != NULL);
}

string ArrayToHex(const uchar &arr[]) {
    string result = "";
    for (int i = 0; i < ArraySize(arr); i++) {
        result += StringFormat("%02X", arr[i]);
    }
    return result;
}

string correctCurrency(string currency) {
   string stdList[71] = { "XAGAUD", "XAGUSD", "AUDCAD", "AUDCNH", "AUDSGD", "CADCHF", "CHFJPY", "CHFSGD", "EURCHF", "EURCZK", "EURDKK", "EURHUF", "EURNOK", "EURNZD", "EURPLN", "EURSEK", "EURSGD", "EURTRY", "EURUSD", "GBPSGD", "NZDCHF", "NZDJPY", "SGDJPY", "USDBRL", "USDCLP", "USDCNH", "USDCOP", "USDCZK", "USDDKK", "USDHKD", "USDHUF", "USDIDR", "USDINR", "USDKRW", "USDMXN", "USDNOK", "USDPLN", "USDSEK", "USDSGD", "USDTHB", "USDTRY", "USDTWD", "USDZAR", "XAUAUD", "XAUEUR", "XAUJPY", "CL-OIL", "UKOUSD", "USOUSD", "XAUUSD", "AUDJPY", "EURAUD", "EURCAD", "GBPAUD", "AUDUSD", "USDCAD", "CADJPY", "EURJPY", "GBPUSD", "NZDCAD", "NZDSGD", "AUDNZD", "NZDUSD", "USDJPY", "AUDCHF", "GBPNZD", "GBPJPY", "USDCHF", "GBPCHF", "GBPCAD", "EURGBP" };
   string suffix = "STD";

   for (int counter = 0; counter <= ArraySize(stdList); counter++) {

      if (currency == stdList[counter]) {
         string stdCurrency = StringFormat("%s-%s", stdList[counter], suffix);
         return stdCurrency;
      }
   }

   return currency;
}

bool checkCurrency(ClientSocket &client, string currency) {
   int currencyIndex = 0;
   string currencies[276] = {"GBPUSD","USDCHF-STD","VISA","CVX","HD","TSM","UNH","AT&T","INTEL","PFIZER","PG","HSBCn","NVS","VZ","ORCL","CISCO","TOYOTA","CITI","KO","BOEING","CMCSA","MA","BUD","PEP","PM","DISNEY","IBM","MMM","NVIDIA","NFLX","BAIDU","JD","NTES","AUDCAD-STD","AUDCHF-STD","AUDJPY-STD","AUDNZD-STD","AUDUSD-STD","CADCHF-STD","CADJPY-STD","CHFJPY-STD","EURAUD-STD","EURCAD-STD","EURCHF-STD","EURGBP-STD","EURJPY-STD","EURNZD-STD","EURUSD-STD","GBPAUD-STD","GBPCAD-STD","GBPCHF-STD","GBPJPY-STD","GBPNZD-STD","GBPUSD-STD","NZDJPY-STD","NZDUSD-STD","USDCAD-STD","USDJPY-STD","AUDSGD-STD","NZDSGD-STD","SGDJPY-STD","USDNOK-STD","USDSEK-STD","EURSGD-STD","NZDCAD-STD","NZDCHF-STD","GBPSGD-STD","USDSGD-STD","USDCNH-STD","AUDCNH-STD","XAUUSD-STD","XAGUSD-STD","SPI200.","DJ30.","Nikkei225.","SP500.","NAS100.","EU50.","FRA40.","ES35.","USDX.","US2000.","VIX.","CHINA50.","BTCUSD","BCHUSD","LTCUSD","XRPUSD","ETHUSD","Cotton-C.","Coffee-C.","OJ-C.","Sugar-C.","NG-C.","GAS-C.","COPPER-C.","Cocoa-C.","GASOIL-C.","USOUSD-STD","UKOUSD-STD","CL-OIL-STD","AAPL","GOOG","MSFT","AMAZON","ALIBABA","JPM","JNJ","EXXON","WFC","BAC","WMT","MCD","SBUX","ABBVIE","TCOM","TSLA","SPOT","UL","CRM","AUDUSD","EURUSD","NZDUSD","USDCAD","USDHKD","USDJPY","USDSGD","USDZAR","USDZAR-STD","SA40.","EOSUSD","XLMUSD","USDTRY-STD","EURTRY-STD","XAUEUR-STD","BTCEUR","ETHEUR","BTCBCH","ETHBCH","BTCETH","BTCLTC","ETHLTC","SHOP","HON","SE","MRNA","SQ","ZM","BNTX","NIO","SNOW","COIN","LULU","XPEV","U","LI","TRMB","SPCE","HOOD","AALG","META","USDINR-STD","USDBRL-STD","ADAUSD","SOLUSD","DOTUSD","UNIUSD","DOGUSD","LNKUSD","HK50ft.","DJ30ft.","NAS100ft.","SP500ft.","CHINA50ft.","BATUSD","IOTUSD","TRXUSD","ZECUSD","ALGUSD","FILUSD","MKRUSD","SHBUSD","AVAUSD","NEOUSD","UKOUSDft-S","HK50.","ETCUSD","NERUSD","ATMUSD","SANUSD","SUSUSD","AXSUSD","CRVUSD","ONEUSD","LRCUSD","INCUSD","XTZUSD","BNBUSD","USDUSC","XPTUSD.","XPDUSD.","Soybean-C.","Wheat-C.","USDUSC.c","CHFSGD-STD","EURNOK-STD","EURPLN-STD","EURSEK-STD","USDMXN-STD","USDPLN-STD","XAGAUD-STD","XAUAUD-STD","BVSPX.","USDBRL","USDCLP","USDCOP","USDIDR","USDKRW","USDTWD","USDTHB","USDCLP-STD","USDCOP-STD","USDIDR-STD","USDKRW-STD","USDTWD-STD","USDTHB-STD","FRA40ft.","JPN225ft.","GRTUSD","USDHUF-STD","EURHUF-STD","GER40.","GER40ft.","UK100.","UK100ft.","ABNB","AMAT","AVGO","AXP","CAT","GS","LMT","NKE","PYPL","UBER","EURCZK-STD","USDCZK-STD","EURDKK-STD","USDDKK-STD","BTCJPY","ETHJPY","USDTJPY","BITO","BITB","ARKB","BTCO","IBIT","GBTC","XAUJPY-STD","EURIBOR3M","EUB10Y","EUB5Y","EUB2Y","EUB30Y","LongGilt","USNote10Y","TWINDEX.","SGP20.","USDHKD-STD","HKTECH.","SOLJPY","ADAJPY","BCHJPY","LTCJPY","XLMJPY","XRPJPY"};

   while (currencyIndex != ArraySize(currencies)) {
      string iterCurrency = currencies[currencyIndex];

      if (iterCurrency == currency) {
         return true;
      }

      currencyIndex++;
   }

   client.Send("[-] Error: Currency not found");
   return false;
}

bool checkTPSL(ClientSocket &client, double tp, double sl) {
   bool tpFlag = false;
   bool slFlag = false;

   if (MathIsValidNumber(tp)) {
      tpFlag = true;
   } else {
      client.Send("[-] Error: TP is not valid");
   }
   
   if (MathIsValidNumber(sl)) {
      slFlag = true;
   } else {
      client.Send("[-] Error: SL is not valid");
   }

   return (tpFlag && slFlag);
}

void checkTicket(ClientSocket &client, int ticket, string log) {
   if (ticket < 0) {
      string errorMessage = StringFormat("[-] Error opening operation: %d", GetLastError());
      client.Send(errorMessage);
      Print(errorMessage);
   } else {
      client.Send("[+] Operation placed successfully");
      client.Send(log);
      Print("[+] Operation placed successfully");
   }
}

void modifySL(int ticket, double ent, double sl, double tp) {
   bool newTicket = OrderModify(ticket, ent, sl, tp, 0, Blue);

   if (!newTicket) {
      string errorMessage = StringFormat("[-] Error modifying order: %d", GetLastError());
      Print(errorMessage);
   }
}

void checkPriceOvertake() {
   for (int closedOrders = OrdersTotal() - 1; closedOrders >= 0; closedOrders--) {
      if (OrderSelect(closedOrders, SELECT_BY_POS, MODE_HISTORY)) {
         //int closedSort = StringToInteger(OrderComment());
         int closedId = OrderMagicNumber();
         int closedTicket = OrderTicket();

         for (int openOrders = OrdersTotal() - 1; openOrders >= 0; openOrders--) {
            if (OrderSelect(openOrders, SELECT_BY_POS, MODE_TRADES)) {
               //int openSort = StringToInteger(OrderComment());
               int openId = OrderMagicNumber();
               int openTicket = OrderTicket();

               if (closedId == openId) {
                  double ent = OrderOpenPrice();
                  double sl = OrderStopLoss();
                  double tp = OrderTakeProfit();

                  if ((sl != ent) && (openId != 0) && (closedId != 0)) {
                     modifySL(openTicket, ent, ent, tp);

                     string modifyLog = StringFormat("[+] Closed ticket %d found, changing SL for ticket %d", closedTicket, openTicket);
                     string magicNumberLog = StringFormat("[!] Magic Number found: %d - %d", openTicket, openId);

                     Print(magicNumberLog);
                     Print(modifyLog);
                  }
               }
            }
         }
      }
   }
}

void buyOrder(ClientSocket &client, string action, string currency, double &tps[], double sl, int id) {
   double accountLot = AccountBalance() / 10000;
   double currentLot = MathFloor(accountLot * 100) / 100;
   string symbol = correctCurrency(currency);

   for (int tpIndex = 0; tpIndex < ArraySize(tps); tpIndex++) {
      double tp = tps[tpIndex];
      string sortNumber = IntegerToString(tpIndex, 0, ' ');
      double ask = MarketInfo(symbol, MODE_ASK);
      string opLog = StringFormat("[+] Opening operation:\n\r< - Action: %s\n\r< - Currency: %s\n\r< - TP: %.2f\n\r< - SL: %.2f", action, symbol, tp, sl);
      string slLog = StringFormat("[-] Error: SL is higher than TP%d", (tpIndex + 1));

      if (checkCurrency(client, symbol) && checkTPSL(client, tp, sl)) {
         if (tp > sl) {
            Print("[+] Opening operation...");
            int ticket = OrderSend(symbol, OP_BUY, currentLot, ask, 3, sl, tp, sortNumber, id, 0, clrGreen);
            checkTicket(client, ticket, opLog);
         } else {
            client.Send(slLog);
         }
      } else {
         client.Send("[-] Bad currency, TP, or SL");
      }

      
      printOrder(action, symbol, tp, (tpIndex + 1), sl, currentLot);
      currentLot = currentLot / 2;
   }
}

void sellOrder(ClientSocket &client, string action, string currency, double &tps[], double sl, int id) {
   double accountLot = AccountBalance() / 10000;
   double currentLot = MathFloor(accountLot * 100) / 100;
   string symbol = correctCurrency(currency);

   for (int tpIndex = 0; tpIndex < ArraySize(tps); tpIndex++) {
      double tp = tps[tpIndex];
      string sortNumber = IntegerToString(tpIndex, 0, ' ');
      double bid = MarketInfo(symbol, MODE_BID);
      string opLog = StringFormat("[+] Opening operation:\n\r< - Action: %s\n\r< - Currency: %s\n\r< - TP: %.2f\n\r< - SL: %.2f", action, symbol, tp, sl);
      string tpLog = StringFormat("[-] Error: SL is lower than TP%d", (tpIndex + 1));

      if (checkCurrency(client, symbol) && checkTPSL(client, tp, sl)) {
         if (tp < sl) {
            Print("[+] Opening operation...");
            int ticket = OrderSend(symbol, OP_SELL, currentLot, bid, 3, sl, tp, sortNumber, id, 0, clrGreen);
            checkTicket(client, ticket, opLog);
         } else {
            client.Send(tpLog);
         }
      } else {
         client.Send("[-] Bad currency, TP, or SL");
      }

      printOrder(action, symbol, tp, (tpIndex + 1), sl, currentLot);
      currentLot = currentLot / 2;
   }
}

void sendOrder(ClientSocket &client, string action, string currency, double sl, double &tps[]) {
   int id = MathRand();

   if (action == "BUY") {
      buyOrder(client, action, currency, tps, sl, id);
   } else if (action == "SELL") {
      sellOrder(client, action, currency, tps, sl, id);
   } else {
      string errorLog = StringFormat("[-] Unrecognized action: %s", action);
      client.Send(errorLog);
   }
}

void printOrder(string action, string currency, double tp, int tpId, double sl, double lot) {
   double ask = MarketInfo(currency, MODE_ASK);
   double bid = MarketInfo(currency, MODE_BID);

   Print("--------------------------------------------------");
   Print("Action: ", action);
   Print("Currency: ", currency);
   Print("Ask: ", ask);
   Print("Bid: ", bid);

   string tpMessage = StringFormat("TP%d: %.2f", tpId, tp);
   Print(tpMessage);

   Print("SL: ", sl);
   Print("Lot: ", lot);
   Print("--------------------------------------------------");
   Print("");
   Print("");

}

void HandleSocketIncomingData(int clientID) {
   ClientSocket *client = clients[clientID];

   bool bForceClose = false;
   string strCommand;
   do {
      strCommand = client.Receive("\r\n");
      
      if (strCommand != "") {
         string command[];
         ushort sepCode;
         string hashKey = "8C7B80AB9278B4F6731F58BA82357C1D781E3E4FEF49F8D8153578942FD9B3EE";

         sepCode = StringGetCharacter(" ", 0);
         StringSplit(strCommand, sepCode, command);
         int commandInputs = ArraySize(command);

         Print("Received: ", strCommand);
         if (commandInputs >= 5 && commandInputs <= 7) {
            string action = command[0];
            string currency = command[1];
            double sl = StringToDouble(command[commandInputs - 2]);
            string password = command[commandInputs - 1];
            double fullLot = AccountBalance() / 10000;
            double lot = MathFloor(fullLot * 100) / 100;

            uchar emptyKey[];
            uchar inputPasswdHash[];
            uchar inputPasswdArray[];

            StringToCharArray(password, inputPasswdArray);
            ArrayResize(inputPasswdArray, ArraySize(inputPasswdArray) - 1);
            CryptEncode(CRYPT_HASH_SHA256, inputPasswdArray, emptyKey, inputPasswdHash);
            
            string inputPasswd = ArrayToHex(inputPasswdHash);

            if (inputPasswd == hashKey) {
               if (commandInputs == 5) {
                  double tp = StringToDouble(command[2]);
                  double tps[1];
                  tps[0] = tp;

                  sendOrder(client, action, currency, sl, tps);

               } else if (commandInputs == 6) {
                  double tp1 = StringToDouble(command[2]);
                  double tp2 = StringToDouble(command[3]);
                  double tps[2];
                  tps[0] = tp1;
                  tps[1] = tp2;

                  sendOrder(client, action, currency, sl, tps);

               } else if (commandInputs == 7) {
                  double tp1 = StringToDouble(command[2]);
                  double tp2 = StringToDouble(command[3]);
                  double tp3 = StringToDouble(command[4]);
                  double tps[3];
                  tps[0] = tp1;
                  tps[1] = tp2;
                  tps[2] = tp3;

                  sendOrder(client, action, currency, sl, tps);

               }
            }
         }
      }
   } while (strCommand != "");

   if (!client.IsSocketConnected() || bForceClose) {
      Print("Client has disconnected");

      delete client;
      
      int ctClients = ArraySize(clients);
      for (int id = clientID + 1; id < ctClients; id++) {
         clients[id - 1] = clients[id];
      }
      ctClients--;
      ArrayResize(clients, ctClients);
   }
}

void OnTick() {
   if (!timer) {
      timer = EventSetMillisecondTimer(TIMER);
   }
   checkPriceOvertake();
}

void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam) {
   if (id == CHARTEVENT_KEYDOWN) {
         
      if (lparam == socket.GetSocketHandle()) {
         Print("New server socket event - incoming connection");
         AcceptNewConnections();

      } else {
         for (int client = 0; client < ArraySize(clients); client++) {
            if (lparam == clients[client].GetSocketHandle()) {
               HandleSocketIncomingData(client);
               return;
            }
         }
      }
   }
}