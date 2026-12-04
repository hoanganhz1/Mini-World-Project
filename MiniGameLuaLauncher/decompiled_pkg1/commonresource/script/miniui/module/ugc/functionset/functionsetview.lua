local FunctionSetView = ClassEx("FunctionSetView", ClassList.UIBaseView)

function FunctionSetView:Create(param)
  return ClassList.FunctionSetView.new(param)
end

function FunctionSetView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2605)
  end
end

function FunctionSetView:GetHandleNodes()
  self.List = self.root:getChild("List")
  self.Mask = self.root:getChild("Mask")
end

function FunctionSetView:InitBtnPos(param, btnDefine)
  self.define.realBtnDefine = {}
  local count = 0
  local notshow = false
  for i = 1, #btnDefine do
    notshow = false
    if btnDefine[i] and btnDefine[i].fucName == "Insert" and param.localtrgger and param.localtrgger == true then
      notshow = true
    end
    if param.ScriptEdit == true and i == 3 then
      notshow = true
    end
    if not notshow and btnDefine[i].isShow then
      count = count + 1
      table.insert(self.define.realBtnDefine, btnDefine[i])
    end
  end
  self.List:setNumItems(count)
end

function FunctionSetView:UpdateItem(i, obj)
  local checked = obj:getController("checked")
  if i % 2 == 0 then
    checked:setSelectedIndex(1)
  else
    checked:setSelectedIndex(0)
  end
  if self.define.realBtnDefine and self.define.realBtnDefine[i] then
    obj:setTitle(self.define.realBtnDefine[i].name)
  end
end
