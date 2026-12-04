local CanViewNotice = Class("CanViewNotice")

function CanViewNotice:GetInst()
  _G.CanViewNotice = ClassList.CanViewNotice.instance()
  return _G.CanViewNotice
end

function CanViewNotice:dealNotice(cfg)
  local ip, uid = nil, AccountManager:getUin()
  if uid == nil or tonumber(uid) == 0 then
    CanViewNoticeLoadNotice:DealNotice(cfg)
    CanViewNoticeLoadNotice:Invoke()
  else
    pcall(function()
      CanViewNoticeStrongPop:DealStrongPop(cfg)
    end)
    pcall(function()
      CanViewNoticeFineNotice:DealFineNotice(cfg)
    end)
    pcall(function()
      CanViewNoticeStartNotice:DealNotice(cfg)
    end)
    pcall(function()
      CanViewNoticeStrongPop:Invoke()
    end)
    pcall(function()
      CanViewNoticeFineNotice:Invoke()
    end)
  end
end

function CanViewNotice:dealFineNotice(cfg)
end

function CanViewNotice:dealLoadingNotice(cfg)
end

function CanViewNotice:dealStartNotice(cfg)
end

function CanViewNotice:GetImgUrl(cfg)
  local langUrl = self:GetLangInfo(cfg, "imageUrl")
  local urlAddress = ClientUrl:GetUrlString("NoticeImgPath")
  return urlAddress .. langUrl
end

function CanViewNotice:GetTitle(cfg)
  return self:GetLangInfo(cfg, "titleTxt")
end

function CanViewNotice:GetContent(cfg)
  return self:GetLangInfo(cfg, "contentTxt")
end

function CanViewNotice:GetScrollerText(cfg)
  return self:GetLangInfo(cfg, "scrollTxt")
end

function CanViewNotice:GetLangInfo(cfg, infoKey)
  local properties = cfg.properties
  local info = ""
  if properties.defaultLanguage and properties.defaultLanguage[infoKey] then
    info = properties.defaultLanguage[infoKey]
  end
  local langEnum = CanViewNotice_lang[get_game_lang()]
  if properties.languages[langEnum] and properties.languages[langEnum][infoKey] then
    info = properties.languages[langEnum][infoKey]
  end
  return info
end

function CanViewNotice:GetTimeTxt(cfg)
  return self:GetLangInfo(cfg, "activityTimeTxt")
end

function CanViewNotice:GetGotoTxt(cfg)
  return self:GetLangInfo(cfg, "buttonTxt")
end

function CanViewNotice:GetOrderNum(cfg)
  local properties = cfg.properties
  return properties.orderNum
end

function CanViewNotice:GetCd(cfg)
  local properties = cfg.properties
  return properties.popSecond
end

function CanViewNotice:GetFixNum(cfg)
  local properties = cfg.properties
  return properties.fixnum
end

function CanViewNotice:GetCfgTime(cfg)
  return cfg.basicCondition.startTimestamp, cfg.basicCondition.endTimestamp
end

function CanViewNotice:GetImageAction(cfg)
  local properties = cfg.properties
  return properties.fixnum
end

if not _G.CanViewNotice then
  _G.CanViewNotice = CanViewNotice:GetInst()
end
