local interface = {}
local mnw = _G.mnw_my_global
local Config = mnw.CONFIG
local getglobal = _G.getglobal

function interface:inherit(superList)
  superList = superList or {}
  
  local function __inherit(cls)
    return setmetatable(cls, {
      __index = function(_, key)
        local supers = cls.__supers
        for i = 1, #supers do
          local super = supers[i]
          if super[key] then
            return super[key]
          end
        end
      end
    })
  end
  
  return __inherit({
    __supers = {
      interface,
      unpack(superList)
    }
  })
end

function interface:my_print(...)
  if Config.bLogOpen then
    print(Config.logPreStr, ...)
  end
end

function interface:isInvalid(obj)
  return obj == nil
end

function interface:make_prop(obj, propName, defaultValue)
  if obj == nil or propName == nil or defaultValue == nil then
    self:my_print("make_prop error", tostring(obj), totring(propName), tostring(defaultValue))
    return
  end
  obj[propName] = defaultValue
  local propNameUpper = propName:gsub("^%l", string.upper)
  obj["get" .. propNameUpper] = function(obj)
    return obj[propName]
  end
  obj["is" .. propNameUpper] = function(obj)
    return obj[propName]
  end
  obj["set" .. propNameUpper] = function(obj, v)
    obj[propName] = v
  end
end

function interface:cacheAllUi(uiAbsNameList, rootUiName)
  local allUi = {}
  for k, uiName in pairs(uiAbsNameList) do
    if type(uiName) == "string" and k ~= "Relative" then
      if type(rootUiName) == "string" then
        uiName = table.concat({rootUiName, uiName}, "")
      end
      allUi[uiName] = getglobal(uiName)
    end
  end
  return allUi
end

function interface:getUiByName(uiName)
  if not (uiName and self.allUi) or not self.uiRootName then
    return nil
  end
  return self.allUi[uiName] or self.allUi[table.concat({
    self.uiRootName,
    uiName
  }, "")]
end

function interface:setUiRootName(uiName)
  self.uiRootName = uiName
end

function interface:uiRootName()
  return self.uiRootName
end

function interface:setUiVisible(ui, bShow)
  if ui then
    if bShow == true then
      ui:Show()
    else
      ui:Hide()
    end
  end
end

function interface:setTextureDetail(obj, huiresXml, uvName, uvType)
  if obj and huiresXml and uvName and uvType then
    obj:SetTextureHuiresXml(huiresXml)
    obj:SetTexUV(uvName)
    obj:setUvType(uvType)
  else
    self:my_print("setTextureDetail error:", huiresXml, uvName, uvType)
  end
end

function interface:ajustScreenScaleX(x)
  local m = x or 0
  local screenScaleX = UIFrameMgr:GetScreenScaleX()
  if 0 < screenScaleX then
    m = m / screenScaleX
  end
  return m
end

function interface:ajustScreenScaleY(y)
  local m = y or 0
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  if 0 < screenScaleY then
    m = m / screenScaleY
  end
  return m
end

function interface:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function interface:getChild(obj, nameListStr)
  obj = tolua.cast(obj, "miniui.GComponent")
  if not obj then
    return nil
  end
  return obj:getChildByPath(nameListStr)
end

function interface:addComponentTouch(obj, clickCallback, rolloverCallback, rolloutCallback)
  obj = tolua.cast(obj, "miniui.GComponent")
  if obj then
    local btnName = "touch_btn_" .. obj:getName()
    if obj:getChild(btnName) then
      return
    end
    local btn = GButton:create()
    btn:setName(btnName)
    obj:addChild(btn)
    btn:setPivot(0.5, 0.5)
    btn:setSize(obj:getWidth(), obj:getHeight())
    if clickCallback then
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, clickCallback)
    end
    if rolloverCallback then
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, rolloverCallback)
    end
    if rolloutCallback then
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, rolloutCallback)
    end
  end
end

class.define("interface", interface)
mnw:SetG("interface", interface)
