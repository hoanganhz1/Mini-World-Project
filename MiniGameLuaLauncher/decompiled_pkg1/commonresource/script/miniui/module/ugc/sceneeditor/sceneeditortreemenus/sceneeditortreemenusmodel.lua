local SceneEditorTreeMenusModel = Class("SceneEditorTreeMenusModel", ClassList.UIBaseModel)

function SceneEditorTreeMenusModel:Create(param)
  return ClassList.SceneEditorTreeMenusModel.new(param)
end

function SceneEditorTreeMenusModel:Init(param)
  self.super:Init(param)
  self:InitMenuCfg()
end

function SceneEditorTreeMenusModel:InitMenuCfg()
  local ret = {}
  self.define.menuCfg = ret
  ret[SceneEditorUIDef.treeMenuType.del] = {text = "\229\136\160\233\153\164"}
  ret[ENTENUM.OBJECT_TYPE.BLOCKS] = {
    text = "\230\150\185\229\157\151\231\187\132\232\138\130\231\130\185"
  }
  ret[ENTENUM.OBJECT_TYPE.UITEXTURE] = {
    text = "\229\155\190\230\150\135\230\152\190\231\164\186\230\157\191\232\138\130\231\130\185"
  }
  ret[ENTENUM.OBJECT_TYPE.GRAPHICS] = {
    text = "\229\155\190\230\150\135\228\191\161\230\129\175\232\138\130\231\130\185"
  }
  ret[ENTENUM.OBJECT_TYPE.GUIDE] = {
    text = "\229\188\149\229\175\188\232\138\130\231\130\185"
  }
  ret[ENTENUM.OBJECT_TYPE.NETVIDEO] = {
    text = "\231\189\145\231\187\156\232\167\134\233\162\145\232\138\130\231\130\185"
  }
  ret[ENTENUM.OBJECT_TYPE.LOCALVIDEO] = {
    text = "\230\156\172\229\156\176\232\167\134\233\162\145\232\138\130\231\130\185"
  }
  ret[ENTENUM.OBJECT_TYPE.GAMERULE] = {
    text = "\230\184\184\230\136\143\232\167\132\229\136\153\232\138\130\231\130\185"
  }
  ret[ENTENUM.OBJECT_TYPE.EMPTY] = {text = "\231\169\186\232\138\130\231\130\185"}
  ret[SceneEditorUIDef.treeMenuType.package] = {
    text = "\228\191\157\229\173\152\228\184\186\233\162\132\229\136\182"
  }
  ret[SceneEditorUIDef.treeMenuType.tool] = {text = "\229\183\165\229\133\183\231\174\177"}
end

function SceneEditorTreeMenusModel:GetComponentList()
  local retList = {}
  self.define.componentList = retList
  local curNode = GetInst("SceneEditorUIDataCenter"):GetCurNode()
  if curNode then
    local ruleMgr = GetInst("RuleMgr")
    local objType = curNode:GetType()
    local allComponents = GetInst("ComponentsMgr"):GetAllComponentData() or {}
    local cfg = {
      "BlockTree",
      "Follower",
      "AdComponent"
    }
    for _, value in pairs(cfg) do
      if allComponents[value] then
        table.insert(retList, table.clone(allComponents[value]))
      end
    end
  end
end
