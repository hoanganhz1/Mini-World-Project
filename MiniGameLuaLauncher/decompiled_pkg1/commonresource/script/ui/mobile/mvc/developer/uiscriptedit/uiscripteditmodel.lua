local uiScriptEditModel = Class("uiScriptEditModel", ClassList.UIBaseModel)

function uiScriptEditModel:Create(param)
  return ClassList.uiScriptEditModel.new(param)
end

function uiScriptEditModel:Init()
  self.data.exampleData = {}
  self.data.exampleData.titles = nil
  self.data.exampleData.selectType = self.define.selectTypeEnum.none
  self.data.exampleData.selectTimes = 0
  self.data.leftTabBtnIndex = 1
  self.data.leftTabBtnInfos = {
    {
      name = "uiScriptEditTabTypeBoxDevEditTrigger",
      nameId = 13001
    },
    {
      name = "uiScriptEditTabTypeBoxScript",
      nameId = 13002
    }
  }
end

function uiScriptEditModel:GetSelectType()
  return self.data.exampleData.selectType
end

function uiScriptEditModel:SetSelectType(selectType)
  self.data.exampleData.selectType = selectType
end

function uiScriptEditModel:GetSelectTimes()
  return self.data.exampleData.selectTimes
end

function uiScriptEditModel:SetSelectTimes(selectTimes)
  self.data.exampleData.selectTimes = selectTimes
end

function uiScriptEditModel:GetTitles()
  return self.data.exampleData.titles
end

function uiScriptEditModel:SetTitles(titles)
  self.data.exampleData.titles = titles
end

function uiScriptEditModel:GetLeftTabBtnsIndex()
  return self.data.leftTabBtnIndex
end

function uiScriptEditModel:SetLeftTabBtnsIndex(index)
  self.data.leftTabBtnIndex = index
end

function uiScriptEditModel:LeftTabBtnInfo(index)
  return self.data.leftTabBtnInfos[index]
end
