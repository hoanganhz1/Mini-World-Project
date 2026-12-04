local FullyCustomModelSelectModel = Class("FullyCustomModelSelectModel", ClassList.UIBaseModel)

function FullyCustomModelSelectModel:Create(param)
  return ClassList.FullyCustomModelSelectModel.new(param)
end

function FullyCustomModelSelectModel:Init()
  self.data.import = {}
  self.data.import.t_actorModel = {}
  self:Refresh()
end

function FullyCustomModelSelectModel:Refresh()
  self.data.selectType = 1
  self.data.exampleTabIndex = 1
  self.data.exampleName = ""
end

function FullyCustomModelSelectModel:LoadModel()
  self.data.import.curSelectType = 1
  self.data.import.curSelectModelIndex = 0
  self.data.import.t_actorModel = {}
  local mapNum = CustomModelMgr:getCustomActorModelNum(MAP_MODEL_CLASS)
  local map = {}
  for i = 1, mapNum do
    local data = CustomModelMgr:getCustomActorModelData(MAP_MODEL_CLASS, i - 1)
    if data and not data.leaveworlddel and CustomModelMgr:getCustomItem(data.modelmark) then
      table.insert(map, {
        modelmark = data.modelmark,
        modelname = data.modelname
      })
    end
  end
  table.insert(self.data.import.t_actorModel, map)
  local resNum = CustomModelMgr:getCustomActorModelNum(RES_MODEL_CLASS)
  local res = {}
  for i = 1, resNum do
    local data = CustomModelMgr:getCustomActorModelData(RES_MODEL_CLASS, i - 1)
    if data then
      table.insert(res, {
        modelmark = data.modelmark,
        modelname = data.modelname
      })
    end
  end
  table.insert(self.data.import.t_actorModel, res)
  self.data.import.maxSlot = math.max(mapNum, resNum)
end

function FullyCustomModelSelectModel:GetActorModelTable()
  return self.data.import.t_actorModel
end

function FullyCustomModelSelectModel:GetMaxSlotNum()
  return self.data.import.maxSlot
end
