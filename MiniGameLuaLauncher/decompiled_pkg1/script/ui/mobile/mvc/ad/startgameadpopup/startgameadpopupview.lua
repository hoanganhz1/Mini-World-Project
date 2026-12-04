local StartGameAdPopupView = Class("StartGameAdPopupView", ClassList.UIBaseView)

function StartGameAdPopupView:Create(param)
  return ClassList.StartGameAdPopupView.new(param)
end

function StartGameAdPopupView:Init()
  self.StartGameAdPopupIcon = getglobal("StartGameAdPopupIcon")
  self.StartGameAdPopupIconName = getglobal("StartGameAdPopupIconName")
  self.StartGameAdPopupDesc = getglobal("StartGameAdPopupDesc")
end

function StartGameAdPopupView:UpdateStartGameAdPopupView(id)
  self.StartGameAdPopupIconName:SetText("")
  self.StartGameAdPopupDesc:SetText("")
  self.StartGameAdPopupIcon:SetTexture("items/unknown.png", true)
  if not id or tonumber(id) == 0 then
    return
  end
  if type(tonumber(id)) ~= "number" then
    local idstr = tostring(id)
    if not idstr then
      return
    end
    local position = string.find(idstr, ",") or 0
    idstr = string.sub(idstr, 0, position - 1)
    id = tonumber(idstr)
    if type(id) ~= "number" then
      return
    end
  end
  local itemDef = ItemDefCsv:get(id)
  if itemDef then
    self.StartGameAdPopupIconName:SetText(itemDef.Name)
    self.StartGameAdPopupDesc:SetText(itemDef.Desc)
  end
  g_SetItemTexture(self.StartGameAdPopupIcon, id)
end
