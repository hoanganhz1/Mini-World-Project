local PlayerModelSelectorMgr = Class("PlayerModelSelectorMgr")
local instance

function PlayerModelSelectorMgr:GetInst()
  if instance == nil then
    instance = ClassList.PlayerModelSelectorMgr.instance()
  end
  return instance
end

function PlayerModelSelectorMgr:Init(param)
  self.define = {}
  self.data = {}
end

function PlayerModelSelectorMgr:OpenSelector(SelectorType)
  print("PlayerModelSelectorMgr:SelectorType = ", SelectorType)
  local thread_event = "PlayerModelSelectorMgr"
  SelectorType = 1
  self.data.curSelectorType = SelectorType
  
  local function OnClose(strType, curTabIndex, curCellIndex)
    local ret = {
      tabIndex = 0,
      cellIndex = 0,
      strType = "cancel"
    }
    if "ok" == strType then
      ret.tabIndex = curTabIndex
      ret.cellIndex = curCellIndex
      ret.strType = "ok"
      if self.data.cellicon then
        self:SetCellIcon(self.data.cellicon, curTabIndex, curCellIndex, SelectorType)
      end
    end
    threadpool:notify(thread_event, ErrorCode.OK, ret)
  end
  
  local param = {}
  if param then
    self.curShowTabList = param.tablist
    param.OnClose = OnClose
    print("param is valid")
    GetInst("UIManager"):Open("PlayerModelSelector", param)
    local code, ret = threadpool:wait(thread_event, 10000000)
    print("OpenSelector:walk:")
    print(code)
    print(ret)
    local id = 0
    if ErrorCode.OK == code and "ok" == ret.strType and ret and 0 < ret.tabIndex and 0 < ret.cellIndex then
      local param = self.data.paramList[SelectorType]
      id = param.tablist[ret.tabIndex].datalist[ret.cellIndex].ID
    end
    print("id = ", id)
    return ret.strType, id, ret
  end
  return 0
end
