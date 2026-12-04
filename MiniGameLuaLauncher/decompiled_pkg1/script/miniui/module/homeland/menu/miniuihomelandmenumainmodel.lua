local MiniUIHomelandMenuMainModel = Class("MiniUIHomelandMenuMainModel")

function MiniUIHomelandMenuMainModel:init(pagram)
  self.data = {}
  self.data.param = pagram
  self.data.type = 9001
  self.data.itemListData = nil
  self.data.materialListData = nil
end

function MiniUIHomelandMenuMainModel:GetType()
  return self.data.type
end

function MiniUIHomelandMenuMainModel:GetIncomingParam()
  return self.data.param
end

function MiniUIHomelandMenuMainModel:SetItemListData(listData)
  self.data.itemListData = listData
end

function MiniUIHomelandMenuMainModel:GetItemListData()
  return self.data.itemListData
end

function MiniUIHomelandMenuMainModel:SetMaterialListData(listData)
  self.data.materialListData = listData
end

function MiniUIHomelandMenuMainModel:GetMaterialListData()
  return self.data.materialListData
end
