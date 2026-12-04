local SceneEditorPanelModel = Class("SceneEditorPanelModel", ClassList.UIBaseModel)

function SceneEditorPanelModel:Create(param)
  return ClassList.SceneEditorPanelModel.new(param)
end

function SceneEditorPanelModel:Init(param)
  self.super:Init(param)
end

function SceneEditorPanelModel:GetListData(param)
  self.define.Empty = 0
  self.define.TiTle = 1
  self.define.Object = 2
  self.define.Component = 3
  self.define.Perf = 4
  local ret = {}
  self.define.listData = ret
  
  local function addTitle(tileName)
    local num = #ret
    local supplement = num % 4
    local appendNum = 0 < supplement and 4 - supplement or 0
    for index = 1, appendNum do
      table.insert(ret, {
        type = self.define.Empty,
        data = {}
      })
    end
    table.insert(ret, {
      type = self.define.TiTle,
      data = {text = tileName}
    })
    for index = 1, 3 do
      table.insert(ret, {
        type = self.define.Empty,
        data = {}
      })
    end
  end
  
  addTitle("\229\136\155\229\187\186\232\138\130\231\130\185")
  local ObjName = {}
  ObjName[ENTENUM.OBJECT_TYPE.BLOCKS] = {
    text = "\230\150\185\229\157\151\231\187\132\232\138\130\231\130\185"
  }
  ObjName[ENTENUM.OBJECT_TYPE.UITEXTURE] = {
    text = "\229\155\190\230\150\135\230\152\190\231\164\186\230\157\191\232\138\130\231\130\185"
  }
  ObjName[ENTENUM.OBJECT_TYPE.GRAPHICS] = {
    text = "\229\155\190\230\150\135\228\191\161\230\129\175\232\138\130\231\130\185"
  }
  ObjName[ENTENUM.OBJECT_TYPE.GUIDE] = {
    text = "\229\188\149\229\175\188\232\138\130\231\130\185"
  }
  ObjName[ENTENUM.OBJECT_TYPE.NETVIDEO] = {
    text = "\231\189\145\231\187\156\232\167\134\233\162\145\232\138\130\231\130\185"
  }
  ObjName[ENTENUM.OBJECT_TYPE.LOCALVIDEO] = {
    text = "\230\156\172\229\156\176\232\167\134\233\162\145\232\138\130\231\130\185"
  }
  ObjName[ENTENUM.OBJECT_TYPE.GAMERULE] = {
    text = "\230\184\184\230\136\143\232\167\132\229\136\153\232\138\130\231\130\185"
  }
  ObjName[ENTENUM.OBJECT_TYPE.EMPTY] = {text = "\231\169\186\232\138\130\231\130\185"}
  for key, value in pairs(ENTENUM.OBJECT_TYPE) do
    table.insert(ret, {
      type = self.define.Object,
      data = {
        objType = value,
        text = ObjName[value] and ObjName[value].text or "\230\156\170\229\174\154\228\185\137" .. value
      }
    })
  end
  addTitle("\229\136\155\229\187\186\231\187\132\228\187\182")
  local curNode = GetInst("SceneEditorUIDataCenter"):GetCurNode()
  if curNode then
    local virtualNode = curNode:GetVirtualNode()
    local components = GetInst("RuleMgr"):GetCanMountComponentList(virtualNode)
    for _, name in ipairs(components or {}) do
      local data = {
        text = name,
        componentData = GetInst("ComponentsMgr"):GetComponentDataByName(name)
      }
      table.insert(ret, {
        type = self.define.Component,
        data = data
      })
    end
  end
  addTitle("\229\136\155\229\187\186\233\162\132\229\136\182")
  local pobjectManager = GetInst("SceneEditorProjectManager")
  local count = pobjectManager:GetProjectCount(SceneEditorProjectLibType.Prefab)
  for i = 1, count do
    local Prefab = pobjectManager:GetProjectByIndex(SceneEditorProjectLibType.Prefab, i)
    table.insert(ret, {
      type = self.define.Perf,
      data = {
        prefData = Prefab,
        text = Prefab:GetName()
      }
    })
  end
end
