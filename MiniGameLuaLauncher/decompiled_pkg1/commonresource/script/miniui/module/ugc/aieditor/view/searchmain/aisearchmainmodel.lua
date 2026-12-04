local AISearchMainModel = ClassEx("AISearchMainModel")

function AISearchMainModel:Create(param)
  return ClassList.AISearchMainModel.new(param)
end

function AISearchMainModel:Init(param)
  print("AISearchMainModel:init")
  self.incomingParam = param.incomingParam or {}
  self._dataAdapter = GetInst("AIDataAdapter")
  self.data = {}
  self.data.blockType = {}
  self.data.hasInit = false
  self.data.blockListTab = {}
  self.data.varlibBlock = {}
  self.data.varlibsorsortTab = {
    {},
    {}
  }
  self.data.curBlockType = self.incomingParam.showBlockType or 0
  self.data.layer2ChooseIdx = {}
  self.data.BlockTypelistPosY = {}
  self.SceneFilterFlag = {
    GLOBAL = 1,
    LOCAL = 2,
    ITEMTYPE = 3,
    TEMPLATE_MAP = 4,
    CUSTOM_UI = 5,
    SELECTOR = 6
  }
end
