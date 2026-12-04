local contextActionService = game:GetService("ContextActionService")
local userInputService = game:GetService("UserInputService")
local WorldService = game:GetService("WorldService")
local isTouchDevice = userInputService.TouchEnabled
local Players = game:GetService("Players")
repeat
  wait(0.5)
until Players.LocalPlayer
local functionTable = {}
local buttonVector = {}
local actionTypeBtn = {}
local actionTypeBtnAddCount = 0
local contextActionBtnRoot
local viewSize = WorldService:GetUISize()
local buttonPositionTable = {
  [1] = Vector2.New(viewSize.x - 300, viewSize.y - 300),
  [2] = Vector2.New(viewSize.x - 200, viewSize.y - 300),
  [3] = Vector2.New(viewSize.x - 100, viewSize.y - 300),
  [4] = Vector2.New(viewSize.x - 300, viewSize.y - 200),
  [5] = Vector2.New(viewSize.x - 200, viewSize.y - 200),
  [6] = Vector2.New(viewSize.x - 100, viewSize.y - 200),
  [7] = Vector2.New(viewSize.x - 300, viewSize.y - 100),
  [8] = Vector2.New(viewSize.x - 200, viewSize.y - 100),
  [9] = Vector2.New(viewSize.x - 100, viewSize.y - 100)
}
local maxButtons = #buttonPositionTable
local curBtnSize = 0
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer.PlayerGui
local contextActionGui

local function createContextActionGui()
  if contextActionGui ~= nil then
    return
  end
  contextActionGui = SandboxNode.new("UIRoot")
  contextActionGui.Parent = playerGui
  contextActionGui.Name = "ContextActionGui"
end

local function createNewButton(actionName, actionData)
  local btn = SandboxNode.new("UIButton")
  btn.Name = "ContextActionButton"
  btn.Parent = contextActionGui
  btn.Size = Vector2.New(89, 91)
  btn.Icon = actionData.image or "sandboxSysId://ministudio/ui/contextActionButton.png"
  btn.Title = actionData.title or ""
  btn.FillColor = ColorQuad.New(255, 255, 255, 0)
  btn.LayoutHRelation = Enum.LayoutHRelation.Right
  btn.LayoutVRelation = Enum.LayoutVRelation.Bottom
  curBtnSize = curBtnSize + 1
  btn.DownEffect = Enum.DownEffect.ColorEffect
  local inputTouchObject = userInputService:GetInputObject(Enum.UserInputType.Touch)
  btn.TouchBegin:Connect(function()
    contextActionService:CallFunction(actionName, Enum.UserInputState.InputBegin, inputTouchObject)
  end)
  btn.TouchMove:Connect(function()
    contextActionService:CallFunction(actionName, Enum.UserInputState.InputChange, inputTouchObject)
  end)
  btn.TouchEnd:Connect(function()
    contextActionService:CallFunction(actionName, Enum.UserInputState.InputEnd, inputTouchObject)
  end)
  return btn
end

local function SetActonTypeButtonStatus(actionTypeInfo, enable)
  local button = actionTypeInfo.button
  button.Visible = enable
end

local function GetActionTypeButton(actionType, subType)
  local actionTypeMap = actionTypeBtn[actionType] or {}
  local subTypeList = actionTypeMap[subType] or {}
  local itemInfo = subTypeList[1] or {}
  return itemInfo.button
end

local function removeButtonByActionType(actionName, actionData)
  local actionType = actionData.actionType
  local subType = actionData.subType
  local actionTypeMap = actionTypeBtn[actionType] or {}
  local subTypeList = actionTypeMap[subType] or {}
  local needActionNewItem = false
  for i, item in ipairs(subTypeList) do
    if item.actionName == actionName then
      needActionNewItem = i == 1
      table.remove(subTypeList, i)
      break
    end
  end
  if needActionNewItem and 0 < #subTypeList then
    SetActonTypeButtonStatus(subTypeList[1], true)
  end
end

local function addButtonByActionType(actionName, actionData, button)
  local actionType = actionData.actionType
  local subType = actionData.subType
  if actionTypeBtn[actionType] == nil then
    actionTypeBtn[actionType] = {}
  end
  local actionTypeMap = actionTypeBtn[actionType]
  if nil == actionTypeMap[subType] then
    actionTypeMap[subType] = {}
  end
  local subTypeList = actionTypeMap[subType]
  actionTypeBtnAddCount = actionTypeBtnAddCount + 1
  table.insert(subTypeList, {
    actionName = actionName,
    actionData = actionData,
    button = button,
    addOrder = actionTypeBtnAddCount
  })
  table.sort(subTypeList, function(item1, item2)
    if item1.actionData.priority == item2.actionData.priority then
      return item1.addOrder > item2.addOrder
    else
      return item1.actionData.priority > item2.actionData.priority
    end
  end)
  if 1 < #subTypeList and subTypeList[1].actionName == actionName then
    SetActonTypeButtonStatus(subTypeList[2], false)
  end
end

function createButton(actionName, actionData)
  local btn = createNewButton(actionName, actionData)
  addButtonByActionType(actionName, actionData, btn)
  local position
  for i = 1, #buttonVector do
    if buttonVector[i] == "empty" then
      position = i
      break
    end
  end
  position = position or #buttonVector + 1
  if position > maxButtons then
    return
  end
  buttonVector[position] = btn
  functionTable[actionName].button = btn
  btn.Position = buttonPositionTable[position]
end

local function removeAction(actionName)
  if not functionTable[actionName] then
    return
  end
  local actionData = functionTable[actionName].actionData
  local actionBtn = functionTable[actionName].button
  if actionBtn then
    for i = 1, #buttonVector do
      if buttonVector[i] == actionBtn then
        buttonVector[i] = "empty"
        break
      end
    end
    actionBtn.Parent = nil
  end
  removeButtonByActionType(actionName, actionData)
  functionTable[actionName] = nil
end

local function addAction(actionName, createTouchBtn, actionData)
  print("addAction begin", actionName)
  if functionTable[actionName] then
    removeAction(actionName)
  end
  functionTable[actionName] = {actionData = actionData}
  if createTouchBtn and isTouchDevice then
    createContextActionGui()
    createButton(actionName, actionData)
  end
  print("addAction end", actionName)
end

contextActionService.BoundActionChanged:connect(function(actionName, changeName, changeTable)
  if functionTable[actionName] and changeTable then
    local button = functionTable[actionName].button
    if button then
      if changeName == "image" then
        button.Icon = changeTable[changeName]
      elseif changeName == "title" then
        button.Title = changeTable[changeName]
      elseif changeName == "description" then
      elseif changeName == "position" then
        button.Position = changeTable[changeName]
      end
    end
  end
end)
contextActionService.BoundActionAdded:connect(function(actionName, createTouchButton, actionData)
  addAction(actionName, createTouchButton, actionData)
end)
contextActionService.BoundActionRemoved:connect(function(actionName, actionData)
  removeAction(actionName)
end)
local boundActions = contextActionService:GetAllBoundActionInfo()
local boundActionsList = {}
for actionName, actionData in pairs(boundActions) do
  table.insert(boundActionsList, {actionName = actionName, actionData = actionData})
end
table.sort(boundActionsList, function(item1, item2)
  return item1.actionData.order > item2.actionData.order
end)
for _, item in ipairs(boundActionsList) do
  local actionName = item.actionName
  local actionData = item.actionData
  addAction(actionName, actionData.createTouchButton, actionData)
end
