local AccountSysDataManager = Class("AccountSysDataManager")
local instance

function AccountSysDataManager:GetInst()
  if instance == nil then
    instance = ClassList.AccountSysDataManager.instance()
  end
  return instance
end

function AccountSysDataManager:Init()
end

function AccountSysDataManager:AbroadEvnNoticePull()
  local downloadXmlRoot = "data/http/config/version.xml"
  local url = GetConfigXmlUrl()
  
  local function DownLoadXmlConfigResult_https(configText)
    if configText ~= nil and configText ~= "" then
      GetClientInfo():onLoadGameVersionXmlAfterDownload(configText)
      Log("call DownLoadXmlConfigResult_https ok")
    else
      Log("call DownLoadXmlConfigResult_https fail")
      local downloadXmlRoot = "data/http/config/version.xml"
      local url2 = GetConfigXmlUrl(true)
      
      local function DownLoadXmlConfigResult_http(configText)
        if configText ~= nil and configText ~= "" then
          GetClientInfo():onLoadGameVersionXmlAfterDownload(configText)
          Log("call DownLoadXmlConfigResult_http ok")
        else
          Log("call DownLoadXmlConfigResult_http fail")
        end
      end
      
      threadpool:work(function()
        ns_http.func.downloadXmlConfig(url2, downloadXmlRoot, DownLoadXmlConfigResult_http)
      end)
    end
  end
  
  threadpool:work(function()
    if GetClientInfo():hasLoadGameVersionXml() then
      return
    end
    ns_http.func.downloadXmlConfig(url, downloadXmlRoot, DownLoadXmlConfigResult_https)
  end)
end
