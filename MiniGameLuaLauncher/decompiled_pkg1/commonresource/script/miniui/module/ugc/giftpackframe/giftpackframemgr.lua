local GiftPackFrameMgr = ClassEx("GiftPackFrameMgr")
local instance

function GiftPackFrameMgr:GetInst()
  if instance == nil then
    instance = ClassList.GiftPackFrameMgr.instance()
  end
  return instance
end

function GiftPackFrameMgr:Init()
  self.selectIdx = 0
  self.gItemID = 0
  self.gPackDef = nil
  self.gOpenType = 0
  self.gPackShorCutIdx = 0
  self.gPackListData = {}
end

function GiftPackFrameMgr:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("GiftPackFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function GiftPackFrameMgr:OpenUI(param)
  param = param or {}
  local autogen = GetInst("MiniUIManager"):GetUI("GiftPackFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture",
      "miniui/miniworld/commonButton",
      "miniui/miniworld/commonFrame"
    })
    SceneEditorUIInterface:OpenUI("GiftPackFrame", "miniui/miniworld/ugc_giftPackFrame", "GiftPackFrameAutoGen", param)
    local autogen = GetInst("MiniUIManager"):GetUI("GiftPackFrameAutoGen")
    if autogen and autogen.ctrl then
      return autogen.ctrl
    end
  end
  return nil
end

function GiftPackFrameMgr:CloseUI()
  GetInst("MiniUIManager"):CloseUI("GiftPackFrameAutoGen")
end

function GiftPackFrameMgr:IsShown()
  return GetInst("MiniUIManager"):IsShown("GiftPackFrameAutoGen")
end

function GiftPackFrameMgr:getWidgets(name)
  local ctrl = self:GetCtrl()
  if ctrl and ctrl.view then
    return ctrl.view.widgets[name]
  end
  return nil
end

function GiftPackFrameMgr:ShowGiftPackFrame(type, itemid, shortcutidx)
  self.gOpenType = type
  self.gItemID = itemid
  self.gPackShorCutIdx = shortcutidx
  local def = DefMgr:getPackGiftDefByItemID(self.gItemID)
  if def then
    self.gPackDef = def
    self:OpenUI()
  end
end

function GiftPackFrameMgr:hideGiftPackFrame()
  self:CloseUI()
end

function GiftPackFrameMgr:getTipsPos(btnName, tipW, tipH)
  local ctrl = self:GetCtrl()
  if ctrl then
    return ctrl:getTipsPos(btnName, tipW, tipH)
  end
end
