function ModsLibList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ModsLib"):UpdateCellInfo(tableView, index)
end

function ModsLibList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ModsLib"):GetCellCount()
end

function ModsLibList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ModsLib"):GetCellSize(index)
end

function ModsLibList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ModsLib"):RecycleCell(cell)
end

MakeModPacket = {
  Success = 0,
  Warning = 1,
  Fail = 2
}

function inspectSelectMod(pluginInfos)
  local tmp = copy_table(pluginInfos)
  local relyInfos = GetInst("ModsLibPkgRedPoint"):FindReliantList(tmp)
  if relyInfos and 0 < #relyInfos then
    local DissPacket = {}
    for i = 1, #relyInfos do
      local stype = relyInfos[i].sType + 1
      local id = relyInfos[i].id
      for j = 1, #pluginInfos do
        if pluginInfos[j].id == relyInfos[i].orginID then
          local def
          if stype == 2 then
            def = BlockDefCsv:get(id, false)
          elseif stype == 3 then
            def = MonsterCsv:get(id, false)
          elseif stype == 4 then
            def = ItemDefCsv:get(id, false)
          elseif stype == 8 then
            def = ModMgr:tryGetStatusDefEx(id) or DefMgr:getStatusDef(id)
          end
          if def and 0 < def.CopyID then
            if def.gamemod and def.gamemod:isExportMod() then
              table.insert(DissPacket, relyInfos[i])
              break
            end
            if def.ModDescInfo then
              local gamemod = ModMgr:getMapModByUUID(def.ModDescInfo.uuid)
              if gamemod and gamemod:isExportMod() then
                table.insert(DissPacket, relyInfos[i])
              end
            end
          end
          break
        end
      end
    end
    if 0 < #DissPacket then
      return MakeModPacket.Fail, DissPacket
    else
      return MakeModPacket.Warning, relyInfos
    end
  end
  return MakeModPacket.Success, {}
end
