local MiniWorksTemplateView = Class("MiniWorksTemplateView", ClassList.UIBaseView)

function MiniWorksTemplateView:Create(param)
  return ClassList.MiniWorksTemplateView.new(param)
end

function MiniWorksTemplateView:Init()
  self.FilterBtnType = getglobal("MiniWorksTemplateTopFrameFilterBtnType")
  self.SortBtnType = getglobal("MiniWorksTemplateTopFrameSortBtnType")
end

function MiniWorksTemplateView:UpdateFilter(lable, order)
  local filterType = self.define.FilterName[lable]
  local sortType = self.define.SortName[order]
  self.FilterBtnType:SetText(filterType)
  self.SortBtnType:SetText(sortType)
end

function MiniWorksTemplateView:UpdateMapList(mapList)
  local maps = getglobal("MiniWorksTemplateMapsList")
  local plane = getglobal(maps:GetName() .. "Plane")
  local height = 0
  for i = 1, self.define.MaxMapCount do
    local archive = getglobal(maps:GetName() .. "Archive" .. i)
    if i <= #mapList then
      archive:Show()
      local y = math.modf((i - 1) / 2)
      height = y * 138 + 8
      if i % 2 == 1 then
        archive:SetPoint("topright", plane:GetName(), "top", -5, height)
      else
        archive:SetPoint("topleft", plane:GetName(), "top", 5, height)
      end
      UpdateSingleArchive(archive, mapList[i], {hideRankTag = false})
    else
      archive:Hide()
    end
  end
  if #mapList == 0 then
    getglobal("MiniWorksTemplateTipsFrame"):Show()
  else
    getglobal("MiniWorksTemplateTipsFrame"):Hide()
  end
  if height + 138 < 600 then
    plane:SetHeight(600)
  else
    plane:SetHeight(height + 138)
  end
end
