SceneTreeDefine = {}
SceneTreeDefine.DataType = {
  Empty = {type = "Empty", classname = nil},
  AssetScene = {
    type = "AssetScene",
    classname = "SceneProject"
  },
  AssetPrefab = {
    type = "AssetPrefab",
    classname = "ScenePrefab"
  },
  Scene = {type = "Scene", classname = "SceneScene"},
  Node = {type = "Node", classname = "SceneNode"},
  Component = {
    type = "Component",
    classname = "SceneComponent"
  },
  PrefabRefer = {
    type = "PrefabRefer",
    classname = "ScenePrefabRefer"
  },
  Number = {
    type = "Number",
    classname = "SceneDataNumber",
    sptype = ScriptParamType.Number
  },
  Boolean = {
    type = "Boolean",
    classname = "SceneDataBoolean",
    sptype = ScriptParamType.Bool
  },
  String = {
    type = "String",
    classname = "SceneDataString",
    sptype = ScriptParamType.String
  },
  Vector3 = {
    type = "Vector3",
    classname = "SceneDataVector3",
    sptype = ScriptParamType.Vec3
  },
  Color = {
    type = "Color",
    classname = "SceneDataColor",
    sptype = ScriptParamType.Color
  },
  Enum = {
    type = "Enum",
    classname = "SceneDataEnum",
    sptype = ScriptParamType.Enum
  },
  Group = {
    type = "Group",
    classname = "SceneDataGroup",
    sptype = ScriptParamType.GroupView
  },
  CheckList = {
    type = "CheckList",
    classname = "SceneDataCheckList",
    sptype = ScriptParamType.CheckList
  },
  Model = {
    type = "Model",
    classname = "SceneDataModel",
    sptype = ScriptParamType.Model
  },
  Area = {
    type = "Area",
    classname = "SceneDataArea",
    sptype = ScriptParamType.Area
  },
  Broadcast = {
    type = "Broadcast",
    classname = "SceneDataBroadcast",
    sptype = ScriptParamType.CustomMsg
  },
  Material = {
    type = "Material",
    classname = "SceneDataMaterial",
    sptype = ScriptParamType.Material
  },
  Action = {
    type = "Action",
    classname = "SceneDataAction",
    sptype = ScriptParamType.Action
  },
  Array = {
    type = "Array",
    classname = "SceneDataArray",
    sptype = ScriptParamType.Array
  },
  PathPoint = {
    type = "PathPoint",
    classname = "SceneDataPathPoint",
    sptype = ScriptParamType.PathPoint
  }
}

function SceneTreeDefine:DataTypeToSPType(datatype)
  local cfg = self.DataType[datatype]
  if not cfg then
    return nil
  end
  return cfg.sptype
end

function SceneTreeDefine:SPTypeToDataType(SPType)
  for datatype, cfg in pairs(self.DataType) do
    if cfg and cfg.sptype and cfg.sptype == SPType then
      return cfg.type
    end
  end
  return self.DataType.Empty.type
end

SceneTreeDefine.SerializeType = {
  NormalSerialize = 1,
  UnSerialize = 2,
  DirectSerialize = 3,
  ComponentMerge = 4,
  WholeCopy = 5,
  NodeCopy = 6
}
SceneTreeDefine.Version_1 = "1.0"
SceneTreeDefine.Version_2 = "2.0"
SceneTreeDefine.Version = SceneTreeDefine.Version_2
SceneTreeDefine.CurProjectVersion = SceneTreeDefine.Version
SceneTreeDefine.NodeType = {Empty = "emptynode", Scene = "scene"}
SceneTreeDefine.ArrayItemName = "_SceneDataArrayItem_"
SceneTreeDefine.ArrayPathPoint = "_ArrayPathPoint_"
SceneTreeDefine.common = {
  show_scenetree = "show_scenetree",
  hide_scenetree = "hide_scenetree",
  select_changed = "select_changed",
  delete_node = "delete_node",
  create_node = "create_node",
  copy_node = "copy_node",
  cmd_update = "cmd_update",
  show_inspector = "show_inspector",
  hide_inspector = "hide_inspector",
  rename_node = "rename_node",
  back_from_create_frame = "back_from_create_frame",
  window_lostfocus = "window_lostfocus",
  window_gainfocus = "window_gainfocus",
  register_undo_redo_btn = "register_undo_redo_btn",
  unregister_undo_redo_btn = "unregister_undo_redo_btn",
  updata_num = "updata_num",
  params_transform_change = "params_transform_change"
}
SceneTreeDefine.SceneTreeMode = {
  Normal = 1,
  SortOrder = 2,
  MultiSelect = 3
}
SceneTreeDefine.NodeMoveMode = {
  Down = 1,
  Up = 2,
  AsChild = 3
}
SceneTreeDefine.BindInstanceMode = {Create = 1, Load = 2}
SceneTreeDefine.CoptNodeMode = {
  NormalCopy = 1,
  NodeToPrefab = 2,
  PrefabToNode = 3,
  PrefabInstance = 4
}
SceneTreeDefine.SceneTreeUIOpType = {Add = 1, Move = 2}
