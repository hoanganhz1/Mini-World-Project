local MiniUIHomepageModel = Class("MiniUIHomepageModel")

function MiniUIHomepageModel:init(param)
  self.data = {}
  self.data.currentUin = 0
  self.data.uinList = {}
  self:setIncomingParam(param)
end

function MiniUIHomepageModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIHomepageModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIHomepageModel:setCurrentUin(currentUin)
  self.data.currentUin = currentUin
end

function MiniUIHomepageModel:getCurrentUin()
  return self.data.currentUin
end

function MiniUIHomepageModel:setUinList(list)
  self.data.uinList = list
end

function MiniUIHomepageModel:getUinList()
  return self.data.uinList
end

function MiniUIHomepageModel:getAccountDisplayInfo(accountInfo)
  if not LoginManager:IsSupportMergeSDK() then
    return
  end
  local currentUin = accountInfo.Uin or 0
  local nickName = accountInfo.NickName or ""
  local text = tostring(currentUin)
  if nickName ~= "" then
    text = text .. "(" .. nickName .. ")"
  end
  local authinfo = accountInfo.authinfo
  DebugMergePrint("getAccountDisplayInfo\232\191\148\229\155\158authinfo=", authinfo)
  if authinfo then
    local base = "ui://login/image/merge"
    if authinfo.login_account_type == LoginManager.EAccountType.Third and authinfo.thirdAppInfo then
      if authinfo.thirdAppInfo.appType == LoginManager.EThirdType.FaceBook then
        local appName = ""
        return {
          iconUrl = base .. "/btn_fb_login",
          name = authinfo.thirdAppInfo.appNickName
        }
      elseif authinfo.thirdAppInfo.appType == LoginManager.EThirdType.Google then
        return {
          iconUrl = base .. "/btn_google_login",
          name = authinfo.thirdAppInfo.appNickName
        }
      end
    elseif authinfo.login_account_type == LoginManager.EAccountType.Mobile and authinfo.mobileInfo then
      local mobile = authinfo.mobileInfo.mobile
      local len = #mobile
      local center = math.ceil(len / 2)
      local maskMobile
      if 8 <= len then
        local head = string.sub(mobile, 1, center - 2)
        local tail = string.sub(mobile, center + 3, len)
        maskMobile = head .. "****" .. tail
      elseif len <= 4 then
        maskMobile = mobile
      else
        local tail = string.sub(mobile, 5, len)
        maskMobile = "****" .. tail
      end
      print("\232\129\154\229\144\136\231\153\187\229\189\149 mobile=", mobile, ",mask_mobile=", maskMobile)
      return {
        iconUrl = base .. "/btn_phone_login",
        mobile = maskMobile,
        name = maskMobile
      }
    end
  end
  return nil
end
