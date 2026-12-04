local NewBattlePassAdvertCtrl = Class("NewBattlePassAdvertCtrl", ClassList.MiniUICommonNodeClass)

local function _LogBPAdvert(...)
  LogBPAdvert("Ctrl-", ...)
end

local EClickEvent = {
  PlayeAdvert = "PlayeAdvert"
}
local EPlayStatus = {
  Requesting = "Requesting",
  UnRequesting = "UnRequesting"
}

function NewBattlePassAdvertCtrl:init(params)
  _LogBPAdvert("init-begin")
  if not self.rootNode then
    return
  end
  local modelClass = params and params.modelClass or "NewBattlePassAdvertModel"
  self.model = ClassList[modelClass]:new()
  self.model.owner = self
  self.model:init(params)
  local viewClass = params and params.viewClass or "NewBattlePassAdvertView"
  self.view = ClassList[viewClass]:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:init(params)
  local servClass = params and params.servClass or "NewBattlePassAdvertService"
  self.service = ClassList[servClass]:new()
  self.service.owner = self
  self.service:init(params)
  self.onClickCallback = {}
  self.onClickCallback[EClickEvent.PlayeAdvert] = function(target)
    threadpool:work(function(thiz)
      thiz._doPlayAdvert(thiz)
    end, target)
  end
  self:refreshBPStatus()
  self.reqStatus = EPlayStatus.UnRequesting
end

function NewBattlePassAdvertCtrl:onClick(event)
  if self.onClickCallback[event] then
    self.onClickCallback[event](self)
  else
    _LogBPAdvert("\233\157\158\230\179\149\231\154\132\231\130\185\229\135\187\228\186\139\228\187\182 event=", event)
  end
end

function NewBattlePassAdvertCtrl:IsIgnore()
  return self.model:isCanPlay() or self.model:getRemainPlayCnt() == 0
end

function NewBattlePassAdvertCtrl:refreshAdvertStatus(data)
  if not data then
    return
  end
  _LogBPAdvert("\229\136\183\230\150\176UI\231\138\182\230\128\129-\230\152\175\229\144\166\229\143\175\230\146\173\230\148\190=", data.isCanPlay, ",hasPlayNum=", data.hasPlayNum, ",totalNum=", data.totalNum)
  self.model:refreshAdvertData(data)
  self:refreshView()
end

function NewBattlePassAdvertCtrl:refreshBPStatus()
  _LogBPAdvert("\232\175\183\230\177\130BP\229\185\191\229\145\138\231\138\182\230\128\129")
  self.service:reqPlayAdvertStatus(cc.handler(self, self.onRefreshBPStatus))
end

function NewBattlePassAdvertCtrl:onRefreshBPStatus(isOK, respData)
  if respData.count > self.model:getMaxPlayCnt() then
    respData.isFull = true
    respData.count = self.model:getMaxPlayCnt()
    self.model:refreshAdvertData({isCanPlay = true})
  end
  if not isOK then
    _LogBPAdvert("\232\175\183\230\177\130\230\146\173\230\148\190\231\138\182\230\128\129-\232\175\183\230\177\130\229\164\177\232\180\165 respData=", respData)
    if respData and respData.isFull then
      self.model:clearRemainPlayCnt(0)
      self:refreshView()
    end
    return
  end
  self.model:setCurPlayCnt(respData.count or 0)
  _LogBPAdvert("\232\175\183\230\177\130\230\146\173\230\148\190\231\138\182\230\128\129-\232\175\183\230\177\130\230\136\144\229\138\159 respData=", respData)
  self:refreshView()
end

function NewBattlePassAdvertCtrl:refreshView()
  local _enableFlag = self.model:isCanPlay() and 1 or 0
  local _remainPlayCnt = self.model:getRemainPlayCnt()
  if _remainPlayCnt == 0 then
    _enableFlag = true
  end
  self.view:updateDisplay({EnableFlag = _enableFlag, RemainPlayCnt = _remainPlayCnt})
end

function NewBattlePassAdvertCtrl:_doPlayAdvert()
  _LogBPAdvert("\232\175\183\230\177\130\230\146\173\230\148\190\229\185\191\229\145\138")
  NewBPAdvertMgr:ReportBPAdvert("ADS_PREPAGE", "page", "click")
  self.reqStatus = EPlayStatus.Requesting
  local _remainPlayCnt = self.model:getRemainPlayCnt()
  if _remainPlayCnt == 0 then
    _LogBPAdvert("\229\137\169\228\189\153\230\172\161\230\149\176\228\184\141\232\182\179")
    ShowGameTips(GetS(32003))
    self:refreshView()
    self.reqStatus = EPlayStatus.UnRequesting
    return
  end
  if not self.model:isCanPlay() then
    _LogBPAdvert("\230\154\130\230\151\182\230\151\160\230\179\149\230\146\173\230\148\190")
    ShowGameTips(GetS(4977))
    self.reqStatus = EPlayStatus.UnRequesting
    return
  end
  NewBPAdvertMgr:PlayAdvert(self.model:getAdvertPos(), cc.handler(self, self._onPlayAdvert))
end

function NewBattlePassAdvertCtrl:_onPlayAdvert(isPlayOK, result)
  if not isPlayOK then
    _LogBPAdvert("\232\175\183\230\177\130BP\229\138\160\231\187\143\233\170\140-\230\151\160\230\179\149\230\146\173\230\148\190 isPlayOK=", isPlayOK, ",result=", result)
    if self.model:getRemainPlayCnt() ~= 0 then
      self.model:refreshAdvertData({isCanPlay = false})
    end
    self:refreshView()
    return
  end
  local _isReqOK, _respData = self.service:reqPlayAdvert()
  if _respData.count > self.model:getMaxPlayCnt() then
    _respData.isFull = true
    _respData.count = self.model:getMaxPlayCnt()
  end
  if not _isReqOK then
    _LogBPAdvert("\232\175\183\230\177\130BP\229\138\160\231\187\143\233\170\140-\232\175\183\230\177\130\229\164\177\232\180\165 _respData=", _respData)
    if _respData and _respData.isFull then
      self.model:clearRemainPlayCnt(0)
      self:refreshView()
    end
    self.reqStatus = EPlayStatus.UnRequesting
    return
  end
  self.model:setCurPlayCnt(_respData.count or 0)
  if self.model:getRemainPlayCnt() ~= 0 then
    self.model:refreshAdvertData({isCanPlay = false})
  end
  self:refreshView()
  self.reqStatus = EPlayStatus.UnRequesting
  _LogBPAdvert("\232\175\183\230\177\130BP\229\138\160\231\187\143\233\170\140-\232\175\183\230\177\130\230\136\144\229\138\159 _respData=", _respData)
  if getglobal("NewBattlePass"):IsShown() then
    GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo(function(data)
      GetInst("UIManager"):GetCtrl("NewBattlePass"):UpdateBPPlayerInfo()
    end, true)
  end
end

function NewBattlePassAdvertCtrl:refrestStatus()
end

function NewBattlePassAdvertCtrl:onRemove()
  self.view:onRemove()
  self.view = nil
  self.model = nil
  self.service = nil
end
