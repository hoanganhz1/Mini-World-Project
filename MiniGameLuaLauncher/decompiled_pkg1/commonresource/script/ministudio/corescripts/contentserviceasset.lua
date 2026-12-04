local WorkSpace = game.WorkSpace
local WorldService = game:GetService("WorldService")
local ContentService = game:GetService("ContentService")
local NotifyAssetFetchStatus = ContentService.NotifyAssetFetchStatus
local NotifyAssetStatusLoading = ContentService.NotifyAssetStatusLoading
local GameSetting = game.GameSetting
local MAX_COUNT = 500
local AssetFetchStautsDesc = {
  [Enum.AssetFetchStatus.None] = "None",
  [Enum.AssetFetchStatus.Loading] = "Loading",
  [Enum.AssetFetchStatus.Success] = "Success",
  [Enum.AssetFetchStatus.Failed] = "Failed",
  [Enum.AssetFetchStatus.TimeOut] = "TimeOut"
}

local function StringSplit(str, delimiter)
  if str == nil or str == "" or delimiter == nil then
    return nil
  end
  local result = {}
  for match in (str .. delimiter):gmatch("(.-)" .. delimiter) do
    table.insert(result, match)
  end
  return result
end

local function TableNum(t)
  local count = 0
  if type(t) == "table" then
    for k, v in pairs(t) do
      count = count + 1
    end
  end
  return count
end

if not GameSetting.ShowAssetLoading then
  return
end
local ContentServiceAssetName = "ContentServiceAsset"
if WorkSpace:FindFirstChild(ContentServiceAssetName) then
  return
end
local LoadingUiMode = {Simple = 1, Detail = 2}
local MinAssetStrLen = 10
local ResId = {
  Bg = "sandboxSysId://ministudio/ui/asset_loading_bg.png",
  BtnClose = "sandboxSysId://ministudio/ui/asset_loading_btn_close.png"
}
local LoadingUi = {}

function LoadingUi:Init()
  if self.isInit or self.root then
    return
  end
  self.isInit = true
  self.mode = LoadingUiMode.Simple
  self.data = {}
  self.copyFlag = 0
  local viewSize = WorldService:GetUISize()
  local SimpleLableWidthFixed = viewSize.x - 200
  local uiRoot = SandboxNode.new("UIRoot")
  uiRoot.Parent = WorkSpace
  uiRoot.Name = ContentServiceAssetName
  self.root = uiRoot
  local bg = SandboxNode.new("UIImage")
  bg.Visible = false
  bg.Parent = self.root
  bg.Pivot = Vector2.New(0, 1)
  bg.Icon = ResId.Bg
  bg.Scale9Grid = Vector4.New(10, 10, 16, 16)
  bg.ScaleType = Enum.ScaleType.Slice
  bg.Position = Vector2.New(20, viewSize.y - 20)
  bg.Click:connect(function()
    if self.mode == LoadingUiMode.Simple then
      self:SwitchUiMode(LoadingUiMode.Detail)
    end
  end)
  self.bg = bg
  local label = SandboxNode.new("UITextLabel")
  label.FontSize = 15
  label.Pivot = Vector2.New(0, 0.5)
  label.Title = ""
  label.TextVAlignment = Enum.TextVAlignment.Center
  label.IsAutoSize = Enum.AutoSizeType.HEIGHT
  label.LayoutHRelation = Enum.LayoutHRelation.Left
  label.Size = Vector2.New(50, 50)
  label.TitleColor = ColorQuad.new(255, 255, 255, 255)
  label.FillColor = ColorQuad.new(0, 0, 0, 0)
  label.Parent = bg
  label.Position = Vector2.New(0, bg.Size.y / 2)
  self.tipLabel = label
  self.adjustLabel = label:Clone()
  self.adjustLabel.Visible = false
  self.uilist = SandboxNode.new("UIList")
  self.uilist.Visible = false
  self.uilist.Padding = Vector4.New(10, 10, 10, 10)
  self.uilist.Size = Vector2.New(1000, 500)
  self.uilist.FillColor = ColorQuad.new(0, 0, 0, 0)
  self.uilist.ScrollType = Enum.ListLayoutType.SINGLE_COLUMN
  self.uilist.OverflowType = Enum.OverflowType.VERTICAL
  self.uilist.LineCount = 0
  self.uilist.ColumnCount = 0
  self.uilist.LineGap = 5
  self.uilist.ColumnGap = 0
  self.uilist.AutoResizeItem = true
  self.uilist.HorizontalAlign = Enum.TextVAlignment.Top
  self.uilist.VerticalAlign = Enum.TextHAlignment.Left
  self.uilist.Parent = bg
  self.uilist.Click:connect(function()
    if self.mode == LoadingUiMode.Detail then
      self.copyFlag = self.copyFlag + 1
      if self.copyFlag > 2 then
        for k, v in pairs(self.data) do
          local srcStr = v
          local ret = StringSplit(v, "||")
          if ret and 1 < #ret then
            srcStr = ret[2]
          end
          print(tostring(srcStr))
        end
        self.copyFlag = 0
      end
    end
  end)
  local btn = SandboxNode.new("UIImage")
  btn.Name = "close"
  btn.Pivot = Vector2.New(1, 1)
  btn.IsAutoSize = true
  btn.Icon = ResId.BtnClose
  btn.LayoutHRelation = Enum.LayoutHRelation.Right
  btn.LayoutVRelation = Enum.LayoutVRelation.Top
  btn.Parent = bg
  btn.Position = Vector2.New(bg.Size.x, bg.Size.y)
  btn.Click:connect(function()
    if self.mode == LoadingUiMode.Simple then
      self:Hide()
    else
      self.copyFlag = 0
      self:SwitchUiMode(LoadingUiMode.Simple)
    end
  end)
  btn.ClickPass = false
  self.btnClose = btn
end

function LoadingUi:ChangeLayout()
  local viewSize = WorldService:GetUISize()
  local SimpleLableWidthFixed = viewSize.x - 200
  local isSimpleMode = self.mode == LoadingUiMode.Simple
  self.tipLabel.Visible = isSimpleMode
  self.uilist.Visible = not isSimpleMode
  if isSimpleMode then
    self:ResetSimpleLayout()
  else
    self:ResetDetailLayout()
  end
  self.btnClose.Position = Vector2.New(self.bg.Size.x, self.bg.Size.y)
end

function LoadingUi:ResetLabelLayout(label, isInUiList)
  if not label then
    return
  end
  isInUiList = isInUiList == true
  local viewSize = WorldService:GetUISize()
  local SimpleLableWidthFixed = viewSize.x - 200
  local SimpleLableHeightFixed = 30
  local tmpLabel = self.adjustLabel
  tmpLabel.Title = label.Title
  if isInUiList then
    label.Pivot = Vector2.New(0, 0)
    SimpleLableWidthFixed = self.uilist.Size.x - self.uilist.Padding.x * 2
  end
  tmpLabel.IsAutoSize = Enum.AutoSizeType.BOTH
  local textSize = tmpLabel:GetTextSize()
  local tRealWidth = SimpleLableWidthFixed > textSize.x and textSize.x or SimpleLableWidthFixed
  local tRealHeight = SimpleLableHeightFixed > textSize.y and textSize.y or SimpleLableHeightFixed
  label.Size = Vector2.New(tRealWidth + (isInUiList and 0 or label.FontSize), tRealHeight)
end

function LoadingUi:ResetSimpleLayout()
  self:ResetLabelLayout(self.tipLabel)
  local OffsetX = 30
  local OffsetY = 20
  self.bg.Size = Vector2.New(self.tipLabel.Size.x + OffsetX, self.tipLabel.Size.y + OffsetY)
  self.tipLabel.Position = Vector2.New(OffsetX / 2, self.bg.Size.y / 2)
end

function LoadingUi:ResetDetailLayout()
  self.bg.Size = Vector2.New(self.uilist.Size.x, self.uilist.Size.y)
  self.uilist.Position = Vector2.New(0, 0)
end

function LoadingUi:Show()
  self.bg.Visible = true
end

function LoadingUi:Hide()
  self.bg.Visible = false
end

function LoadingUi:SwitchUiMode(uiMode)
  if self.mode == uiMode then
    return
  end
  self.mode = uiMode
  self:RefreshUiList()
  self:ChangeLayout()
  self:Show()
end

function LoadingUi:SetData(data)
  if type(data) ~= "table" then
    return
  end
  self.data = data
  if #self.data < 1 then
    return
  end
  local srcStr = self.data[#self.data]
  local ret = StringSplit(srcStr, "||")
  if ret and 1 < #ret then
    srcStr = ret[1]
  end
  self.tipLabel.Title = srcStr
  self:RefreshUiList()
  self:ChangeLayout()
  self:Show()
end

function LoadingUi:RefreshUiList()
  self.uilist:ClearAllChildren()
  if type(self.data) ~= "table" or #self.data < 1 then
    return
  end
  if self.mode == LoadingUiMode.Simple then
    return
  end
  for i, itemData in ipairs(self.data) do
    if type(itemData) == "string" and string.len(itemData) > MinAssetStrLen then
      self.tipLabel.Position = Vector2.New(0, 0)
      local item = self.tipLabel:Clone()
      item.Visible = true
      local srcStr = itemData
      local ret = StringSplit(srcStr, "||")
      if ret and 1 < #ret then
        srcStr = ret[1]
      end
      item.Title = srcStr
      self:ResetLabelLayout(item, true)
      item.Parent = self.uilist
    end
  end
end

local ContentServiceAsset = {}

function ContentServiceAsset:Init()
  self:InitUi()
  self.assetFetchStatusList = {}
  self.assetFetchStatuLoadingsList = {}
  self.allAssetFetchStatus = {}
end

function ContentServiceAsset:InitUi()
  if not self.ui then
    self.ui = LoadingUi
    self.ui:Init()
  end
end

function ContentServiceAsset:SetAssetFetchStatus(text)
  self.assetFetchStatusLabel.Title = text or ""
end

function ContentServiceAsset:DoShowAssetFetchStatus()
  if self.isSHowingAssetFetchStatus then
    return
  end
  self.isSHowingAssetFetchStatus = true
  while TableNum(self.assetFetchStatusList) > 0 do
    local data = {}
    local str
    for k, v in pairs(self.assetFetchStatusList) do
      local status = self.allAssetFetchStatus[k]
      if status == Enum.AssetFetchStatus.Success or status == Enum.AssetFetchStatus.Failed or status == Enum.AssetFetchStatus.None then
        self.assetFetchStatusList[k] = nil
      else
        str = ContentService:GetAssetStatusInfo(k)
        if string.len(str) > MinAssetStrLen then
          if #data > MAX_COUNT then
            table.remove(data, 1)
          end
          table.insert(data, str)
        end
      end
    end
    self.ui:SetData(data)
    wait(1)
  end
  self.isSHowingAssetFetchStatus = false
end

if not WorkSpace:FindFirstChild(ContentServiceAssetName) then
  ContentServiceAsset:Init()
end
NotifyAssetStatusLoading:connect(function(contentid, curNum, maxNum)
  local numStr = "Asset:" .. tostring(curNum) .. "/" .. tostring(maxNum) .. " "
  ContentServiceAsset.assetFetchStatusList[contentid] = numStr .. tostring(contentid) .. " status:" .. AssetFetchStautsDesc[Enum.AssetFetchStatus.Loading]
  ContentServiceAsset.assetFetchStatuLoadingsList[contentid] = true
end)
NotifyAssetFetchStatus:connect(function(contentid, status)
  ContentServiceAsset.allAssetFetchStatus[contentid] = status
  ContentServiceAsset.assetFetchStatuLoadingsList[contentid] = status ~= Enum.AssetFetchStatus.Success and status ~= Enum.AssetFetchStatus.Failed
  ContentServiceAsset:DoShowAssetFetchStatus()
end)
