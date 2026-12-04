local PackageEditorFeatureEditFrameMgr = ClassEx("PackageEditorFeatureEditFrameMgr")
local instance

function PackageEditorFeatureEditFrameMgr:GetInst()
  if instance == nil then
    instance = ClassList.PackageEditorFeatureEditFrameMgr.instance()
  end
  return instance
end

function PackageEditorFeatureEditFrameMgr:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("PackageEditorFeatureEditFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function PackageEditorFeatureEditFrameMgr:OpenUI(param)
  param = param or {}
  local autogen = GetInst("MiniUIManager"):GetUI("PackageEditorFeatureEditFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture",
      "miniui/miniworld/commonButton",
      "miniui/miniworld/commonFrame"
    })
    SceneEditorUIInterface:OpenUI("PackageEditorFeatureEditFrame", "miniui/miniworld/ugc_singleEditorFrame", "PackageEditorFeatureEditFrameAutoGen", param)
    local autogen = GetInst("MiniUIManager"):GetUI("PackageEditorFeatureEditFrameAutoGen")
    if autogen and autogen.ctrl then
      return autogen.ctrl
    end
  end
  return nil
end

function PackageEditorFeatureEditFrameMgr:CloseUI()
  local bClearRes = true
  if GetInst("SingleEditorFrameManager"):IsShown() then
    bClearRes = false
  end
  GetInst("MiniUIManager"):CloseUI("PackageEditorFeatureEditFrameAutoGen", bClearRes)
end

function PackageEditorFeatureEditFrameMgr:IsShown()
  return GetInst("MiniUIManager"):IsShown("PackageEditorFeatureEditFrameAutoGen")
end

function PackageEditorFeatureEditFrameMgr:getWidgets(name)
  local ctrl = self:GetCtrl()
  if ctrl and ctrl.view then
    return ctrl.view.widgets[name]
  end
  return nil
end
