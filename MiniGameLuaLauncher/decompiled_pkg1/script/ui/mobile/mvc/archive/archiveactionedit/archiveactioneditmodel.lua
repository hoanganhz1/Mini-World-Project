local ArchiveActionEditModel = Class("ArchiveActionEditModel", ClassList.UIBaseModel)

function ArchiveActionEditModel:Create(param)
  return ClassList.ArchiveActionEditModel.new(param)
end

function ArchiveActionEditModel:Init()
  self.data.leftTabBtnIndex = 0
  self.data.leftTabBtnInfos = {
    {
      name = "ArchiveActionEditTabTypeBoxBasicActions",
      nameId = 20382
    },
    {
      name = "ArchiveActionEditTabTypeBoxBasicExpression",
      nameId = 20383
    }
  }
end

function ArchiveActionEditModel:GetLeftTabBtnsIndex()
  return self.data.leftTabBtnIndex
end

function ArchiveActionEditModel:LeftTabBtnInfo(index)
  return self.data.leftTabBtnInfos[index]
end
