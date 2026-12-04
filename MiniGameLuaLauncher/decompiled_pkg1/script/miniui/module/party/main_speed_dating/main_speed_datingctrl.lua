local main_speed_datingCtrl = Class("main_speed_datingCtrl", ClassList.UIBaseCtrl)

function main_speed_datingCtrl:Create(param)
  return ClassList.main_speed_datingCtrl.new(param)
end

function main_speed_datingCtrl:Init(param)
  self.super:Init(param)
end

function main_speed_datingCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.checkMapIndex = GetInst("MatchPartyInterface").checkMapIndex
  standReportEvent("9809", "QUICK_MATCH", "", "view")
end

function main_speed_datingCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameLevel(1007)
  for i, v in ipairs(self.checkMapIndex) do
    if self.checkMapIndex[i] == 1 then
      self.view.widgets["checked" .. i]:getController("c1"):setSelectedIndex(1)
    end
    if self.checkMapIndex[i] == 0 then
      self.view.widgets["checked" .. i]:getController("c1"):setSelectedIndex(0)
    end
  end
  local cnt = 0
  for i, v in ipairs(GetInst("MatchPartyInterface"):GetMatchMapIds()) do
    local mapPlayerNums = GetInst("RoomService").m_quickupRentPlayerNum
    local mapCnt = mapPlayerNums[v] or 0
    cnt = cnt + mapCnt
  end
  self.view.widgets.title_quantity:setText(string.format(GetS(102621), cnt))
end

function main_speed_datingCtrl:Reset()
  self.super:Reset()
end

function main_speed_datingCtrl:FGUIHandleEvent(eventName)
end

function main_speed_datingCtrl:CheckSelectTips()
  for i, v in ipairs(self.checkMapIndex) do
    if v == 0 then
      return false
    end
  end
  ShowGameTips(GetS(102622))
  return true
end

function main_speed_datingCtrl:selectIndex(index)
  if self.checkMapIndex[index] == 1 then
    self.checkMapIndex[index] = 0
    setkv("quickmatch", self.checkMapIndex)
    self.view.widgets["checked" .. index]:getController("c1"):setSelectedIndex(0)
    return
  end
  if self.checkMapIndex[index] == 0 then
    self.checkMapIndex[index] = 1
    setkv("quickmatch", self.checkMapIndex)
    self.view.widgets["checked" .. index]:getController("c1"):setSelectedIndex(1)
    self:CheckSelectTips()
    return
  end
end

function main_speed_datingCtrl:Checked1Click()
  self:selectIndex(1)
end

function main_speed_datingCtrl:Checked2Click()
  self:selectIndex(2)
end

function main_speed_datingCtrl:Checked3Click()
  self:selectIndex(3)
end

function main_speed_datingCtrl:Checked4Click()
  self:selectIndex(4)
end

function main_speed_datingCtrl:Btn_returnClick()
  GetInst("MiniUIManager"):CloseUI("main_speed_datingAutoGen")
end

function main_speed_datingCtrl:Btn_quick_matchClick()
  if self:CheckSelectTips() then
    return
  end
  local selectIndex = {}
  for i, v in ipairs(self.checkMapIndex) do
    if v == 0 then
      table.insert(selectIndex, i)
    end
  end
  GetInst("MatchPartyInterface"):StartMatch(selectIndex)
end
