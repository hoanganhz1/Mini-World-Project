local MaterialLibPluginSelectCtrl = Class("MaterialLibPluginSelectCtrl", ClassList.UIBaseCtrl)

function MaterialLibPluginSelectCtrl:Create(param)
  return ClassList.MaterialLibPluginSelectCtrl.new(param)
end

function MaterialLibPluginSelectCtrl:Init()
  self.define.tabConfig = {
    {index = 1, nameId = 16101}
  }
  self.define.curPluginIndex = 1
end

function MaterialLibPluginSelectCtrl:Start()
end

function MaterialLibPluginSelectCtrl:Refresh()
  self.model:LoadDataList()
  self:InitListView()
end

function MaterialLibPluginSelectCtrl:Show()
end

function MaterialLibPluginSelectCtrl:Reset()
end

function MaterialLibPluginSelectCtrl:ClosedClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MaterialLibPluginSelectCtrl:ConfirmClicked()
  local data = self.model.data.list[self.define.curPluginIndex]
  if data then
    local uuid = data.uuid
    local isOnSale = GetInst("ResourceService"):IsPluginPackageOnSale(uuid)
    local isLatestUploaded = IsLocalPluginPackageLatestUploaded(uuid)
    if isOnSale then
      MessageBox(5, GetS(33203), function(btn)
        if btn == "left" then
        elseif btn == "right" then
          local function callback()
            local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibMine")
            
            if ctrl and ctrl.RefreshBtnClick then
              ctrl:RefreshBtnClick("", true)
            end
          end
          
          GetInst("ResourceService"):UpdatePluginPackageShopItemResource(uuid, callback)
        end
        self:ClosedClicked()
      end, nil, nil, nil, true)
      GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameLeftBtnName"):setText(GetS(970))
      GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameRightBtnName"):setText(GetS(33191))
    elseif not isLatestUploaded then
      MessageBox(5, GetS(33205), function(btn)
        if btn == "left" then
        elseif btn == "right" then
          local function callback(error, data)
            ShowLoadLoopFrame(false)
            
            if error == PluginPackageErrorCode.OK then
              ShowGameTips(GetS(33208))
              self:Refresh()
            elseif error == PluginPackageErrorCode.UPLOADING_PROGRESS then
            else
              ShowGameTips(GetS(16123))
            end
          end
          
          local modData = ModMgr:findModFromLibrary(uuid)
          local fileName = modData:getModDirTolua()
          local transData = {uuid = uuid, resType = PLUGIN_PACKAGE_TYPE}
          ShowLoadLoopFrame(true, "file:MaterialLibPluginSelectCtrl -- func:ConfirmClicked")
          GetInst("ResourceService"):ReqPreUploadCdnUrlForPluginPackage(fileName, transData, callback)
        end
      end, nil, nil, nil, true)
      GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameLeftBtnName"):setText(GetS(970))
      GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameRightBtnName"):setText(GetS(33144))
    else
      data.pluginData, data.pluginResLegal = GetInst("ResourceService"):GetPluginPreviewData(uuid)
      local param = {
        showType = 1,
        createType = SkuType.plugin,
        otherData = data
      }
      GetInst("UIManager"):Open("MaterialLibItemDetail", param)
      self:ClosedClicked()
    end
  end
end

function MaterialLibPluginSelectCtrl:InitListView()
  local num = #self.model:GetDataList()
  if num == 0 then
    self.view:ShowEmptyView()
  else
    self.view:HideEmptyView()
    self.view:UpdateListView()
  end
end

function MaterialLibPluginSelectCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "MaterialLibPluginItem" .. uiidx, "MaterialLibPluginBtnTemplate", "MaterialLibPluginSelectListView")
  else
    cell:Show()
  end
  local index = idx + 1
  local data = self.model:GetDataByIndex(index)
  self.view:UpdatePluginItem(cell, data, index)
  return cell
end

function MaterialLibPluginSelectCtrl:GetCellCount()
  return #self.model:GetDataList()
end

function MaterialLibPluginSelectCtrl:GetCellSize(idx)
  local w, h = 258, 180
  local column = idx % 3
  local offset_x = column * w + 8
  local offset_y = 15
  return offset_x, offset_y, w, h
end

function MaterialLibPluginSelectCtrl:OnPluginItemClicked()
  local index = this:GetClientID() + 1
  if self.define.curPluginIndex ~= index then
    self.view:UpdateItemsSelected(index)
  end
end

function MaterialLibPluginSelectCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end
