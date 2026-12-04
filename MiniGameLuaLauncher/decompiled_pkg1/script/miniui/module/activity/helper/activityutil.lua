local ActivityUtil = Class("ActivityUtil")
local instance

function ActivityUtil:GetInst()
  if instance == nil then
    instance = ClassList[self.className].instance()
  end
  return instance
end

function ActivityUtil:openWeixin()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("openWechat"):setSignature("()V"):build():invokeStatic()
    end)
  elseif GetClientInfo():isApple() then
    local imgPath = ""
    local url = ""
    local title = ""
    local text = ""
    SdkManager:startOnlineShare(NewShareMainButtonType.FxWx, imgPath, url, title, text)
  end
end

function ActivityUtil:openQq()
  if GetClientInfo() and GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("openQQ"):setSignature("()V"):build():invokeStatic()
    end)
  elseif GetClientInfo() and GetClientInfo():isApple() then
    local imgPath = ""
    local url = ""
    local title = ""
    local text = ""
    SdkManager:startOnlineShare(NewShareMainButtonType.FxQQ, imgPath, url, title, text)
  end
end
