local NewBattlePassAdvertView = Class("NewBattlePassAdvertView")

local function _LogBPAdvert(...)
  print("View-", ...)
end

local clickTime

local function _isAllowClick()
  local current = os.time()
  if clickTime and current <= clickTime + 0.1 then
    return false
  end
  clickTime = current
  return true
end

function NewBattlePassAdvertView:init(_params)
  LogBPAdvert("[init]")
  clickTime = nil
  if not self.rootNode then
    return
  end
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.listenerList = {}
  self.btn_list = {PlayeAdvert = nil}
  self:initUI()
  self:regUIEvent()
end

function NewBattlePassAdvertView:updateDisplay(displayData)
  if not displayData then
    return
  end
  if displayData.EnableFlag then
    self.btn_list.PlayeAdvert:setGrayed(displayData.EnableFlag == 0)
  end
  local remainPlayCnt = displayData.RemainPlayCnt
  if remainPlayCnt then
    self.text_remainCnt:setText(GetS(70568, remainPlayCnt))
  end
end

function NewBattlePassAdvertView:initUI()
  _LogBPAdvert("\229\136\157\229\167\139\229\140\150UI")
  self.btn_list.PlayeAdvert = self.rootNode:getChildByPath("btn_play")
  self.btn_list.PlayeAdvert:setVisible(false)
  self.text_remainCnt = self.rootNode:getChildByPath("btn_play.txt_count")
  self:updateDisplay({EnableFlag = 0, RemainPlayCnt = 0})
  threadpool:work(function()
    threadpool:wait(0)
    self:RefreshScreenAdapter()
  end)
end

function NewBattlePassAdvertView:regUIEvent()
  _LogBPAdvert("\230\179\168\229\134\140UI\228\186\139\228\187\182")
  if self.listenerList then
    for k, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.listenId)
    end
  end
  self.listenerList = {}
  for event, btnObj in pairs(self.btn_list) do
    local listenId = GetInst("MiniUIEventDispatcher"):addEventListener(btnObj, UIEventType_Click, cc.handler(self, self.onClickBtn))
    btnObj.event = event
    table.insert(self.listenerList, {listenId = listenId, obj = btnObj})
  end
end

function NewBattlePassAdvertView:onClickBtn(obj, key, ...)
  local tb = {
    ...
  }
  if not _isAllowClick() then
    _LogBPAdvert("\229\177\143\232\148\189\231\130\185\229\135\187\229\164\170\229\191\171")
    return
  end
  _LogBPAdvert("\232\167\166\229\143\145\231\130\185\229\135\187\228\186\139\228\187\182")
  self.owner:onClick(obj.event)
end

function NewBattlePassAdvertView:onRemove()
  self.btn_list = {PlayeAdvert = nil}
end

function NewBattlePassAdvertView:RefreshScreenAdapter()
  if not self.btn_list.PlayeAdvert then
    return
  end
  local _btnContent = getglobal("NewBattlePassPlayContentdBtn")
  if not _btnContent then
    return
  end
  local _nodeInfo = {node = _btnContent}
  
  local function _getNodeRect(nodeInfo)
    local rect = nodeInfo.node:getAbsRect()
    return {
      getWidth = function()
        return rect:getWidth()
      end,
      getHeight = function()
        return rect:getHeight()
      end,
      getLeft = function()
        return rect.m_nLeft
      end,
      getTop = function()
        return rect.m_nTop
      end,
      getRealLeft = function()
        return nodeInfo.node:GetRealLeft()
      end,
      getRealTop = function()
        return nodeInfo.node:GetRealTop()
      end
    }
  end
  
  local function _resetComponent(nodeInfo)
    local rect = _getNodeRect(nodeInfo)
    local clientWidth, clientHeight = GetClientInfo():getClientWindowSize(0, 0)
    local size = self.rootNode:getSize()
    local width = rect:getWidth()
    local height = rect:getHeight()
    local edge = 0
    local wpos = {
      x = rect.getLeft() + width * 0.49 + edge,
      y = rect.getTop() + height * -0.69
    }
    local lpos = self.rootNode:globalToLocal(wpos)
    lpos.y = lpos.y / clientHeight * size.height
    lpos.x = lpos.x / clientWidth * size.width
    self.btn_list.PlayeAdvert:setPosition(lpos.x, lpos.y)
  end
  
  _resetComponent(_nodeInfo)
  self.btn_list.PlayeAdvert:setVisible(true)
end
