local CreateServer_ManagementView = Class("CreateServer_ManagementView", ClassList.UIBaseView)

function CreateServer_ManagementView:Create(param)
  return ClassList.CreateServer_ManagementView.new(param)
end

function CreateServer_ManagementView:Init(param)
  self.super:Init(param)
  self.pageInfo = {}
  self.frameName = {
    "CreateServer_Info",
    "CreateServer_BaseSetting",
    "CreateServer_PlayerSetting",
    "CreateServer_Archive",
    "CreateServer_Status"
  }
  self.packagename = "Cloud_Server"
end

function CreateServer_ManagementView:InitView()
  self.frame_root = self.root:getChild("root")
  self.tabcontr = self.root:getController(self.define.tab_contr)
  self.bg = self.root:getChild("img_popup_white")
  local bg_height = self.bg:getHeight()
  local bgpos = self.bg:localToGlobal({0, 0})
  self.bgpos_y = bgpos.y + bg_height
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreateServer_ManagementView:CreatePage(param, parent)
  if not param.packagename and not param.name then
    return
  end
  local node = UIPackage:createObject(param.packagename, param.name)
  if not node then
    return
  end
  if not parent then
    return
  end
  parent:addChild(node)
  node:setSize(parent:getWidth(), parent:getHeight())
  node:addRelation(parent, Size_RelationType)
  node:setVisible(false)
  node:center(true)
  node:setName(param.classlua)
  local nodecode = ClassList[param.classlua].new(param)
  nodecode:setRoot(node)
  nodecode:onLoad()
  nodecode:init(param.param)
  self.pageInfo[param.index] = {}
  self.pageInfo[param.index].obj = node
  self.pageInfo[param.index].code = nodecode
end

function CreateServer_ManagementView:closeAllPage()
  for k, v in pairs(self.pageInfo) do
    if k and v then
      v.code:onRemove(true)
      v.obj:removeFromParent()
      self.pageInfo[k] = nil
    end
  end
end

function CreateServer_ManagementView:ShowPage(page, param)
  if page then
    if self.pageInfo[self.currentPage] then
      self.pageInfo[self.currentPage].obj:setVisible(false)
      self.pageInfo[page].code:onHide()
    end
    if self.pageInfo[page] then
      self.pageInfo[page].obj:setVisible(true)
      self.pageInfo[page].code:onShow(param)
    end
    self.currentPage = page
  end
end

function CreateServer_ManagementView:GetPageCodeCtrl(page)
  if self.pageInfo and self.pageInfo[page] then
    return self.pageInfo[page].code.ctrl
  end
  return nil
end

function CreateServer_ManagementView:ShowSubFrame(index)
  if index == self.define.curtabIndex then
    return
  end
  if not self:GetPageCodeCtrl(index) then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_hpm_common",
      "miniui/miniworld/c_hpm_common_big0",
      "miniui/miniworld/Cloud_Server",
      "miniui/miniworld/createRoomNew"
    })
    local param = {}
    param.packagename = self.packagename
    param.name = self.frameName[index]
    param.classlua = self.frameName[index] .. "AutoGen"
    param.index = index
    param.param = {
      pos_y = self.bgpos_y
    }
    self:CreatePage(param, self.frame_root)
    self:ShowPage(index)
    self.tabcontr:setSelectedIndex(index - 1)
    self.define.curtabIndex = index
  else
    self:ShowPage(index)
    self.tabcontr:setSelectedIndex(index - 1)
    self.define.curtabIndex = index
  end
end
