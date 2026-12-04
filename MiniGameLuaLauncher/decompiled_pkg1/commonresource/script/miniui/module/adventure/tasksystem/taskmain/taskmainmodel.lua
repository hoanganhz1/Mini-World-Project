local TaskMainModel = Class("TaskMainModel")

function TaskMainModel:init()
  self.tabTag = 0
  self.chooseIndex = 0
  self.itemComp = {}
  self.selectItem = nil
end

function TaskMainModel:setCurTab(tag)
  self.tabTag = tag
end

function TaskMainModel:getCurTab()
  return self.tabTag
end

function TaskMainModel:setChooseItem(index)
  self.chooseIndex = index
end

function TaskMainModel:getChooseItem()
  return self.chooseIndex
end

function TaskMainModel:clearCurItemComp()
  self.itemComp = {}
end

function TaskMainModel:setCurItemComp(item)
  table.insert(self.itemComp, item)
end

function TaskMainModel:getCurItemComp()
  return self.itemComp or {}
end

function TaskMainModel:setCurSelectItem(item)
  self.selectItem = item
end

function TaskMainModel:getCurSelectItem()
  return self.selectItem or nil
end
