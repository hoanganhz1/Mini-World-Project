local MiniWorksPopupsModel = Class("MiniWorksPopupsModel", ClassList.UIBaseModel)

function MiniWorksPopupsModel:Create(param)
  return ClassList.MiniWorksPopupsModel.new(param)
end

function MiniWorksPopupsModel:Init(param)
  self.data.login = true
  self.data.popupsdata = {}
  self.data.tipsdataList = {}
  self.data.tipsdata = {}
  self:initTipsDataList()
end

function MiniWorksPopupsModel:initTipsDataList()
  if ns_data.server_map_homepage and ns_data.server_map_homepage.popups then
    self.data.popupsdata = ns_data.server_map_homepage.popups
    for k, v in pairs(ns_data.server_map_homepage.popups) do
      if type(v) == "table" then
        table.insert(self.data.tipsdataList, v)
      end
    end
  end
  self:initTipsData()
end

function MiniWorksPopupsModel:initTipsData()
  if #self.data.tipsdataList > 0 then
    for i = #self.data.tipsdataList, 1, -1 do
      local tipsdata = self.data.tipsdataList[i]
      if IsCheck_IPAndLangs(tipsdata) then
        self.data.tipsdata = tipsdata
        break
      end
    end
  end
end
