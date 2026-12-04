local DeveloperDialogCtrl = Class("DeveloperDialogCtrl", ClassList.UIBaseCtrl)
local sID = "10001"
local cID = "CONTENT_PAGE_DEVELOPER"

function DeveloperDialogCtrl:Create(param)
  return ClassList.DeveloperDialogCtrl.new(param)
end

function DeveloperDialogCtrl:Init(param)
  self.needShow = true
end

function DeveloperDialogCtrl:Start()
end

function DeveloperDialogCtrl:Refresh()
  local uin = self.model:GetIncomingParam().uin or self.lastUin
  if self.lastUin ~= uin then
    self.lastUin = uin
    self.view:RefreshView()
    self:RefreshProfile(uin)
    ShowLoadLoopFrame(true, "GetMapsByUin")
    self.model:GetMapsByUin(uin, function(result)
      ShowLoadLoopFrame(false, "GetMapsByUin")
      self.view:InitMapList()
    end)
    self.model:GetDeveloperLevelByUin(uin, function(result)
      self.view:UpdateStartLevel(result)
    end)
  end
  standReportEvent(sID, cID, "Developer_detail", "view", {standby3 = uin})
end

function DeveloperDialogCtrl:RefreshProfile(_uin)
  ShowLoadLoopFrame(true, "RefreshProfile")
  _uin = _uin or self.lastUin
  self.model:GetDeveloperProfileByUin(_uin, function(result)
    if self.lastUin == _uin and result and result.ret == 0 and result.profile then
      self.view:ShowProfile(result.profile, _uin)
      ShowLoadLoopFrame(false, "RefreshProfile")
    end
  end)
end

function DeveloperDialogCtrl:RefreshFollow(isFollowed)
  self.view:SwitchFollow(isFollowed)
end

function DeveloperDialogCtrl:Reset()
end

function DeveloperDialogCtrl:OnClickClose()
  self.needShow = false
  GetInst("UIManager"):Close("DeveloperDialog")
end

function DeveloperDialogCtrl:OnClickSwitchFollow(type)
  local uin = self.lastUin
  TakeOrCancleSubscribeCommonHandle(type, uin)
  if type == 1 then
    standReportEvent(sID, cID, "Follow", "click", nil)
  end
end

function DeveloperDialogCtrl:OnClickMap()
  local index = this:GetParentFrame():GetClientUserData(0)
  local map = self.model:GetMaps()[index]
  local param = {}
  param.map = map
  param.IsShownMore = false
  param.categoryId = cID
  GetInst("UIManager"):Open("MapDialog", param)
  standReportEvent(sID, cID, "Developer_game", "click", {
    cid = map.WID or map.wid,
    uin = self.lastUin
  })
end

function DeveloperDialogCtrl:UpdateMapCell(tableView, idx)
  print("DeveloperDialogCtrl:UpdateMapCell")
  local index = idx + 1
  local map = self.model:GetMaps()[index]
  local cell = self.view:CreateMapCell(tableView, idx)
  standReportEvent(sID, cID, "Developer_game", "view", {
    cid = map.WID or map.wid
  })
  self.view:ShowMap(map, cell)
  cell:SetClientUserData(0, index)
  return cell
end

function DeveloperDialogCtrl:MapCellCount(tableView)
  print("DeveloperDialogCtrl:MapCellCount")
  local _maps = self.model:GetMaps()
  return #_maps
end

function DeveloperDialogCtrl:MapCellSize(tableView, idx)
  print("DeveloperDialogCtrl:MapCellSize")
  local duration = math.mod(idx, 3)
  return duration * 274, 18, 256, 194
end

function DeveloperDialogCtrl:CellWillRecycle(tableView, cell)
  print("DeveloperDialogCtrl:CellWillRecycle")
  if cell then
    cell:Hide()
  end
end

function RefreshDeveloper(isFollowed)
  print("RefreshDeveloper")
  if getglobal("DeveloperDialog"):IsShown() then
    local ctrl = GetInst("UIManager"):GetCtrl("DeveloperDialog")
    ctrl:RefreshFollow(isFollowed)
  end
end

function CloseDeveloperDialog()
  print("CloseDeveloperDialog")
  if getglobal("DeveloperDialog"):IsShown() then
    GetInst("UIManager"):Close("DeveloperDialog")
  end
end

function CheckDeveloperDialog()
  local ctrl = GetInst("UIManager"):GetCtrl("DeveloperDialog")
  if ctrl and ctrl.needShow then
    GetInst("UIManager"):Open("DeveloperDialog")
  end
end
