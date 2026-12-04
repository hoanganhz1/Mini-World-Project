local MiniUIDownLoaderModel = Class("MiniUIDownLoaderModel")

function MiniUIDownLoaderModel:init()
  print("MiniUIDownLoaderModel:init")
end

function MiniUIDownLoaderModel:SetMainItemType(type)
  self.itemType = type
end

function MiniUIDownLoaderModel:GetMainItemType()
  return self.itemType
end
