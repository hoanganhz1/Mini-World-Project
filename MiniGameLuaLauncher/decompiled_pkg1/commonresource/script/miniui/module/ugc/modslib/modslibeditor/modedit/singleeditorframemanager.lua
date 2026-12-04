local SingleEditorFrameManager = ClassEx("SingleEditorFrameManager")
local instance

function SingleEditorFrameManager:GetInst()
  if instance == nil then
    instance = ClassList.SingleEditorFrameManager.instance()
  end
  return instance
end

function SingleEditorFrameManager:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("SingleEditorFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function SingleEditorFrameManager:OpenUI(param)
  param = param or {}
  local autogen = GetInst("MiniUIManager"):GetUI("SingleEditorFrameAutoGen")
  if autogen and autogen.ctrl then
    GetInst("MiniUIManager"):ShowUI("SingleEditorFrameAutoGen")
    return autogen.ctrl
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture",
      "miniui/miniworld/commonButton",
      "miniui/miniworld/commonFrame",
      "miniui/miniworld/c_miniwork"
    })
    SceneEditorUIInterface:OpenUI("SingleEditorFrame", "miniui/miniworld/ugc_singleEditorFrame", "SingleEditorFrameAutoGen", param)
    local autogen = GetInst("MiniUIManager"):GetUI("SingleEditorFrameAutoGen")
    if autogen and autogen.ctrl then
      return autogen.ctrl
    end
  end
  return nil
end

function SingleEditorFrameManager:CloseUI()
  GetInst("MiniUIManager"):CloseUI("SingleEditorFrameAutoGen")
end

function SingleEditorFrameManager:IsShown()
  return GetInst("MiniUIManager"):IsShown("SingleEditorFrameAutoGen")
end

function SingleEditorFrameManager:getWidgets(name)
  local ctrl = self:GetCtrl()
  if ctrl and ctrl.view then
    return ctrl.view.widgets[name]
  end
  return nil
end

function SingleEditorFrameManager:setWidgetsVisible(name, visible)
  if self:getWidgets(name) then
    self:getWidgets(name):setVisible(visible)
  else
    if not self.widgetVisible then
      self.widgetVisible = {}
    end
    self.widgetVisible[name] = visible
  end
end

function SingleEditorFrameManager:saveWidgetsText(name, text)
  if not self.widgetText then
    self.widgetText = {}
  end
  self.widgetText[name] = text
end

function SingleEditorFrameManager:getWidgetsText(name)
  if self:getWidgets(name) then
    return self:getWidgets(name):getText()
  end
  if self.widgetText and self.widgetText[name] then
    return self.widgetText[name]
  end
  return ""
end

function SingleEditorFrameManager:ResetSingleEditorBtn(isShown)
  if self:GetCtrl() then
    self:GetCtrl():ResetSingleEditorBtn(isShown)
  end
end
