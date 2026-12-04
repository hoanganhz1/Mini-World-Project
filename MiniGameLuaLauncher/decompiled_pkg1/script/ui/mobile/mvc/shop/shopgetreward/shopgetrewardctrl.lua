local ShopGetRewardCtrl = Class("ShopGetRewardCtrl", ClassList.UIBaseCtrl)

function ShopGetRewardCtrl:Create(param)
  return ClassList.ShopGetRewardCtrl.new(param)
end

function ShopGetRewardCtrl:Init(param)
  self.define.ListDef = {
    list_width = 513,
    list_height = 200,
    cell_rows = 4,
    cell_cols = 3,
    cell_width = 117,
    cell_height = 117,
    cell_tmpl = "Reward_cellTemplate2",
    view_name = "ShopGetRewardList"
  }
end

function ShopGetRewardCtrl:Refresh()
  self.model:Refresh()
  self.view:UpdateUI(false)
  self.view:UpdateListView()
end

function ShopGetRewardCtrl:Reset()
  self.model:Reset()
end

function ShopGetRewardCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close("ShopGetReward")
end

function ShopGetRewardCtrl:GetRewardBtn_OnClick()
  local lastCell = self.model:GetCurCellUI()
  if lastCell then
    self.view:ResetCellUI(lastCell, nil, false)
  end
  local index = this:GetClientID()
  local lastIndex = self.model:GetCurCellIndex()
  if 0 < lastIndex and index == lastIndex then
    self.view:UpdateUI(false)
    self.model:SetCurCellIndex(-1)
    self.model:SetCurCellUI(nil)
  else
    self.model:SetCurCellIndex(index)
    self.model:SetCurCellUI(this)
    self.view:UpdateUI(true)
    self.view:ResetCellUI(this, nil, true)
  end
end

function ShopGetRewardCtrl:OKBtn_OnClick()
  local curIndex = self.model:GetCurCellIndex()
  if curIndex and 0 <= curIndex then
    local ItemID = self.model:GetRewardItemID() or 0
    local ItemNum = self.model:GetRewardNum() or 0
    local SelectConfig = self.model:GetRewardDataByIndex(curIndex + 1)
    local SelectID = SelectConfig and SelectConfig[1] or 0
    local SelectNum = SelectConfig and SelectConfig[2] or 0
    local ItemData = self.model:GetRewardData()
    if 0 < ItemID and 0 < ItemNum and 0 < SelectID and 0 < SelectNum then
      local function callback(ret)
        ShowLoadLoopFrame(false)
        
        if ret and ret.ret == 0 then
          local itemIdList = {}
          table.insert(itemIdList, {id = SelectID, num = SelectNum})
          if ret.extend and ret.extend[1] and ret.extend[1].id and ret.extend[1].minibean then
            table.insert(itemIdList, {
              id = 10000,
              num = ret.extend[1].minibean
            })
            ShowGameTipsWithoutFilter(GetS(5295, ret.extend[1].minibean), 3)
          end
          GetInst("UIManager"):GetCtrl("ShopGetReward"):CloseBtn_OnClick()
          SetGameRewardFrameInfo(GetS(3403), itemIdList, nil, function()
            GetInst("UIManager"):GetCtrl("ShopWareInfo"):OnUpdateUI()
            ItemNum = ItemNum - 1
            if 0 < ItemNum then
              local param = {
                ItemID = ItemID,
                ItemNum = ItemNum,
                ItemData = ItemData
              }
              GetInst("UIManager"):Open("ShopGetReward", param)
            end
          end)
        end
      end
      
      local s1 = http_getS1()
      local cf_url = string.format("%s/miniw/php_cmd?act=treasure_box_item_select&items=%d&select=%s&%s", g_http_root_map, ItemID, tostring(SelectID), s1)
      ShowLoadLoopFrame(true, "file:ShopGetRewardCtrl -- func:OKBtn_OnClick")
      ns_http.func.rpc(cf_url, callback, nil, nil, true)
    end
  end
end

function ShopGetRewardList_tableCellAtIndex(tableView, idx)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopGetReward")
  local listDef = ctrl.define.ListDef
  local view_name = listDef.view_name
  local cell_tmpl = listDef.cell_tmpl
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  local data = ctrl.model:GetRewardDataByIndex(idx + 1)
  if data then
    ctrl.view:ResetCellUI(cell, data)
  end
  return cell
end

function ShopGetRewardList_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopGetReward")
  return ctrl.model:GetRecordCellCount()
end

function ShopGetRewardList_tableCellSizeForIndex(tableView, idx)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopGetReward")
  local listDef = ctrl.define.ListDef
  local colidx = math.mod(idx, listDef.cell_rows)
  return colidx * 127, 10, listDef.cell_width, listDef.cell_height
end

function ShopGetRewardList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
