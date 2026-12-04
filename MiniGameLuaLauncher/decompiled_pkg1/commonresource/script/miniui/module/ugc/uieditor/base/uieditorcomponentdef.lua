local UIEditorComponentDef = Class("UIEditorComponentDef")
local instance

function UIEditorComponentDef:GetInst()
  if instance == nil then
    instance = ClassList.UIEditorComponentDef.instance()
  end
  return instance
end

function UIEditorComponentDef:Init()
  self:Reset()
end

function UIEditorComponentDef:Reset()
end

function UIEditorComponentDef:getCsvResPathById(id)
  local def = DevUIResourceCsv:get(id)
  if def then
    return def.Url
  end
  return ""
end

function UIEditorComponentDef:getAttrByCreateInfo(param)
  local cfg = {
    scaleX = 1,
    scaleY = 1,
    alpha = 100,
    visible = true,
    relation = {0, 0},
    angle = 0,
    platformShow = 0,
    color = {
      r = 255,
      g = 255,
      b = 255
    },
    overflowType = VISIBLE_OverflowType,
    pivotX = 0,
    pivotY = 0,
    sizeRelation = NODE_SIZE_RELATION_ABSOLUTE
  }
  if param.uiType == UICOMPONENT_LABEL then
    cfg.width = 76
    cfg.height = 20
    cfg.fontSize = 18
    cfg.text = param.content
    cfg.color = {
      r = 0,
      g = 0,
      b = 0
    }
  elseif param.uiType == UICOMPONENT_INPUT then
    cfg.width = 85
    cfg.height = 26
    cfg.fontSize = 18
    cfg.text = param.content
    cfg.color = {
      r = 0,
      g = 0,
      b = 0
    }
  elseif param.uiType == UICOMPONENT_TEXTURE then
    cfg.resId = param.resId
    cfg.flip = 0
  elseif param.uiType == UICOMPONENT_BUTTON then
    cfg.resId = param.resId
    cfg.text = ""
    cfg.fontSize = 18
    cfg.flip = 0
  end
  if param.uiType == UICOMPONENT_LABEL or param.uiType == UICOMPONENT_INPUT then
    cfg.horizontalAlign = DEVUI_TEXT_HORIZONTAL_ALIGN_CENTER
    cfg.verticalAlign = DEVUI_TEXT_VERTICAL_ALIGN_CENTER
    cfg.autoSizeType = 0
    cfg.enableOutline = false
    cfg.outlineColor = {
      r = 0,
      g = 0,
      b = 0
    }
    cfg.outlineSize = 2
    cfg.enableShadow = false
    cfg.shadowColor = {
      r = 0,
      g = 0,
      b = 0
    }
    cfg.angle = 0
    cfg.distance = 8
  else
    cfg.scale9GridSwitch = 0
    cfg.scale9GridX = 0
    cfg.scale9GridY = 0
    cfg.scale9GridWidth = 8
    cfg.scale9GridHeight = 8
  end
  return cfg
end
