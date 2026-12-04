AIDefine = {
  NodeType = {
    Undefine = 0,
    Argument = 1,
    Outputer = 2,
    Root = 10,
    TaskLua = 11,
    TaskCpp = 12,
    Sequence = 100,
    Selector = 101,
    Parallel = 102,
    Decorator = 200,
    Loop = 201,
    Fail = 202,
    Successful = 203,
    Invert = 204,
    Condition = 1000
  },
  ProjLib = {
    Main = "data/CustomAI"
  },
  InputType = {
    Undefine = 0,
    Label = 50,
    Value = 100,
    Boolean = 101,
    Dropdown = 102,
    LabelDropdown = 103,
    Vec3 = 104,
    Color = 105,
    LabelBoolean = 200,
    LabelVaule = 201
  },
  ValueType = {
    String = "string",
    Number = "number",
    Boolean = "boolean",
    Table = "table",
    Vector3 = "vector3",
    Object = "object",
    ArrayNumber = "arraynumber",
    Item = "item",
    ArrayItem = "arrayitem",
    ArrayObject = "arrayobject",
    ArrayString = "arraystring",
    Player = "player",
    ArrayPlayer = "arrayplayer",
    ArrayVector3 = "arrayvector3",
    Area = "area",
    ArrayArea = "arrayarea",
    ArrayBool = "arraybool",
    ActorType = "actortype",
    ArrayActorType = "arrayactortype",
    BlockType = "blocktype",
    ArrayBlockType = "arrayblocktype",
    ItemType = "itemtype",
    ArrayItemType = "arrayitemtype",
    EffectType = "effecttype",
    ArrayEffectType = "arrayeffecttype",
    Timer = "timer",
    ArrayTimer = "arraytimer"
  },
  ParamType = {
    Input = 1,
    Library = 2,
    Block = 3,
    Variable = 4,
    Enum = 5,
    TranParam = 6,
    Object = 7
  },
  AIBlockType = {
    Event = 1,
    Decorator = 2,
    Combine = 3,
    Condition = 4,
    Action = 5,
    Value = 6,
    Variable = 7,
    MapVar = 8,
    CusArg = 9
  },
  AIVarlibType = {GameVarlib = 1, BlackBorad = 2},
  customType = {VAR = 1, MESSAGE = 2},
  ActorGameModNotCreate = "actor_game_mod_not_create"
}
AIDefine.NodeName = {
  UnDefine = "UnDefine",
  TaskLua = "BTNodeTaskLua",
  ConditionLua = "BTNodeConditionLua"
}
AIDefine.ProjectClass = {Official = "official", User = "user"}
AIDefine.SortType = {CreateTime = 1, ModifyTime = 2}
AIDefine.ProjectCopyMode = {Init = 1, Copy = 2}
AIDefine.LeftOrRight = {Left = 0, Right = 1}
AIDefine.TaskMethodType = {
  SetVariable = 1,
  CallAPI = 2,
  GenCall = 3,
  SpecialCode = 4,
  LastParamSetVariable = 5
}
AIDefine.editor_zorder = {topTouch = 2000, tipNode = 3000}
AIDefine.TouchModel = {
  None = 0,
  Drag_Block = 1,
  Canvas_Scale = 2
}
AIDefine.merge = {
  None = 0,
  Be_Decorator = 1,
  Be_param = 2,
  Be_delete = 3
}
AIDefine.blockFlgKey = {
  isBox = "isBox",
  varid = "varid",
  isTemplete = "isInTheTempleteList",
  ingoreRightClick = "ingoreRightClick"
}
AIDefine.msg = {
  set_no_touchable = "SetNoTouchable",
  reset_touchable = "resetTouchable",
  CLICK_BEGIN = "clickHappen",
  CLICK_EMPTY = "CLICK_EMPTY",
  NEW_BLOCK = "addNewBlock",
  PICK_UP_BLOCK = "pickUpOneBlock",
  PICK_UP_BLOCK_OK = "pickUpOneBlockDataOk",
  CLICK_BLOCK = "CLICK_BLOCK",
  CLICK_BLOCK_PARAMS = "CLICK_BLOCK_PARAMS",
  SET_BLOCK_PARAMS = "AISET_BLOCK_PARAMS",
  OPEN_BLOCK_TEMPLETE_LIST = "openRightTempleteList",
  CLOSE_BLOCK_TEMPLETE_LIST = "closeRightTempeteList",
  BLOCK_TEMPLETE_LIST_OPEND = "rightTempleteListOpened",
  CLICK_BLOCK_ON_TEMPLETE_LIST = "clickBlockOnTempleteListCreateBlock",
  CLICK_TEMPLETE_BOX_BLOCK = "clickTheBoxBlock",
  CLICK_TEMPLATE_NODE = "CLICK_TEMPLATE_NODE",
  CLICK_SEARCH_TEMPLATE_CANCEL = "clickSearchTemplateCancel",
  CLOSE_SEARCH = "closeSearch",
  CLICK_SEARCH_TEMPLATE = "clickSearchTemplate",
  CLICK_SEARCH_TEMPLATE2 = "CLICK_SEARCH_TEMPLATE2",
  CLICK_SEARCH_CBSELECTOR2 = "CLICK_SEARCH_CBSELECTOR2",
  CHANGE_SELECTOR_TAB = "CHANGE_SELECTOR_TAB",
  DRAG_BLOCK_TOUCHBIGIN = "DRAG_BLOCK_TOUCHBIGIN",
  DRAG_BLOCK_TOUCHEND = "DRAG_BLOCK_TOUCHEND",
  DRAG_BLOCK_MOVING = "BlockIsMoving",
  PLACE_BLOCK = "placeABlockAtPos",
  PLACE_BLOCK_DATA = "placeABlockAtPosData",
  SYNC_BLOCK_RECT = "notifyBlockRange",
  SYNC_COMMENTS_RECT = "notifyCommentsRange",
  TO_STAGELAYER_POS = "GlobalPosToStagerLayerPos",
  SMALL_BTN_CLICK = "clickSmallBtn",
  BIG_BTN_CLICK = "clickBigBtn",
  MOVE_LAYER = "moveLayer",
  STAGELAYER_SCALE_CHANGE = "stageLayerChange",
  CMD_LEFT_UPDATE = "leftTimeUpdate",
  SHOW_TOP_MENU = "showStageLayerMenu",
  CLOSE_CUSTOMBLOCK_MENU = "closeCustomBlockMenu",
  SHOW_CUSTOMBLOCK_MENU = "showCustomBlockMenu",
  SHOW_VAREDIT_ITEMMENU = "showVarEditItemMenu",
  SHOW_TREELIST_ITEMMENU = "showTreeListItemMenu",
  SHOW_BLOCK_MENU = "showBlockMenu",
  SHOW_COMMENTS_MENU = "showCommentsMenu",
  CLOSE_COMMENTS_MENU = "closeCommentsMenu",
  CLOSE_ITEMMENU = "closeItemMenu",
  SHOW_VAR_MENU = "showVarlibMenu",
  SHOW_UNLINK_LINE = "showUnlinkLineMenu",
  ITEM_MENU_BTN_INSERT_VAR = "itemMenuInsert",
  ITEM_MENU_BTN_COPY_VAR = "itemMenuCopy",
  ITEM_MENU_BTN_RENAME_VAR = "itemMenuRename",
  ITEM_MENU_BTN_DELETE_VAR = "itemMenuDelete",
  MENU_BTN_CLEAR_WORKSPACE = "clearWorkSpace",
  MENU_BTN_COMMENTS_WORKSPACE = "CommentsWorkSpace",
  MENU_BTN_PASTE_BLOCK = "PasteCopyBlock",
  MENU_BTN_COPY_COMMENTS = "copyComments",
  MENU_BTN_PASTE_COMMENTS = "PasteCopyComments",
  MENU_BTN_COPY_AND_PASTE_COMMENTS = "copyAndPasteComments",
  MENU_BTN_DELETE_COMMENTS = "deleteComments",
  DRAG_COMMENTS_MOVING = "DragCommentsMoving",
  MENU_BTN_COPY_NODE = "CopyBlock",
  MENU_BTN_COPY_NODE_AND_CHILD = "CopyBlockAndChild",
  MENU_BTN_UNLINK_NODE = "UnlinkNode",
  MENU_BTN_DELETE_NODE = "deleteNode",
  MENU_BTN_UNLINK_LINE = "UnlinkNodeLine",
  MENU_BTN_DELETE_NODE_AND_CHILD = "deleteNodeAndChild",
  MENU_BTN_COMMENTS_BLOCK = "menuBtnCommentsBlock",
  COPY_FROM_CURRENT_SELECT_BLOCK = "copyCurBlock",
  DELETE_CURRENT_SELECT_BLOCK = "deleteCurrentSel",
  CREATE_CUSTOM_VAR = "createCustomVar",
  SAVE_CUSTOM_VAR = "saveCustomVar",
  DELETE_CUSTOM_VAR = "deleteCustomVar",
  AFTER_CLOSE_SELECTOR = "afterCloseSelector",
  CLOSE_CUSTOM_VIEW = "closeCustomView",
  SHOW_CUSTOMVAR_Detail = "SHOW_CUSTOMVAR_Detail",
  SHOW_VAR_REQ = "SHOW_VAR_REQ",
  SWITCH_TREE_LIST = "refreshTreeList",
  OPEN_TREE_LIST = "openTreeList",
  CLOSE_TREE_LIST = "closeTreeList",
  RESET_WORKSPACE = "resetWorkSpace",
  RENAME_TREE_PROJECT = "treeProjectRename",
  COPY_TREE_PROJECT = "copyTreeProject",
  DELETE_TREE_PROJECT = "deleteTreeProject",
  UPDATE_PROJECT_NAME = "updateProjectName",
  SHOW_PROJECT_DELETE_TIP = "showProjectDeleteTip",
  SHOW_VAR_DELETE_TIP = "SHOW_VAR_DELETE_TIP",
  SHOW_PROJECT_BIND_LIST = "showProjectBindedList",
  CLOSE_SELECTOR = "closeSelector",
  SHOW_CUSTOM_VIEW = "showCustomView",
  CUSTOMVIEW_NAMECHANGED = "customViewNameChanged",
  CUSTOMVAR_NAMECHANGED = "customVarNameChanged",
  SHOW_LINE = "showLine",
  UPDATE_BLOCK_LINK_LINE = "updateLinkLine",
  END_LINK_LINE = "endLinkLine",
  REMOVE_LINE = "removeLine",
  LINE_LINK_TO_POS = "tryLinkToPos",
  REFRESH_ALLNODE_RUNIDX = "refreshAllRunIndex",
  DEBUG_MODE_SWITCH = "debugModeSwitch",
  INSPECTOR_DESCCHANGED = "inspectorDescChanged",
  INSPECTOR_PARAMCHANGED = "inspectorParamChanged",
  SCREEN_SIZE_CHANGE = "screenChangeSize",
  DEBUG_VIEW_SIZE_CHANGE_END = "debugViewChangeSizeEnd",
  SET_STAGE_LAYER_MOUSE_WHEEL = "setStageLayerMouseWheel",
  OPEN_BLOCK_WIKI_VIEW = "OPEN_BLOCK_WIKI_VIEW",
  CLOSE_BLOCK_WIKI_VIEW = "CLOSE_BLOCK_WIKI_VIEW",
  MOUSE_ROLLOUT_BLOCK = "MOUSE_ROLLOUT_BLOCK",
  MOUSE_ROLLOVER_BLOCK = "MOUSE_ROLLOVER_BLOCK",
  MOUSE_ROLLOUT_WIKI_TIP = "MOUSE_ROLLOUT_WIKI_TIP",
  MOUSE_ROLLOVER_WIKI_TIP = "MOUSE_ROLLOVER_WIKI_TIP",
  BLOCK_MASK_TOUCH_BEGIN = "BLOCK_MASK_TOUCH_BEGIN",
  BLOCK_MASK_TOUCH_MOVE = "BLOCK_MASK_TOUCH_MOVE",
  BLOCK_MASK_TOUCH_END = "BLOCK_MASK_TOUCH_END",
  BLOCK_MASK_MOUSE_WHEEL = "BLOCK_MASK_MOUSE_WHEEL",
  MENU_BTN_CTRL_DESC = "showHideBlockDesc",
  CLOSE_BLOCK_DESC_WINDOW = "closeEventBlockDesc",
  SHOW_SELECTOR_BOARDCAST_ITEMMENU = "SHOW_SELECTOR_BOARDCAST_ITEMMENU",
  ITEM_MENU_BTN_RENAME_BROADCAST = "ITEM_MENU_BTN_RENAME_BROADCAST",
  EDIT_BROADCAST_CLICK = "EDIT_BROADCAST_CLICK",
  ITEM_MENU_BTN_DELETE_BROADCAST = "ITEM_MENU_BTN_DELETE_BROADCAST",
  CUSTOMNODE_CHANGESIZE = "CUSTOMNODE_CHANGESIZE",
  CUSTOMBLOCK_NAMECHANGED = "CUSTOMBLOCK_NAMECHANGED",
  CREATE_BROADCAST = "CREATE_BROADCAST",
  EDIT_BROADCAST = "EDIT_BROADCAST",
  RENAME_BROADCAST = "RENAME_BROADCAST",
  DELETE_BROADCAST = "DELETE_BROADCAST",
  DELETE_BROADCAST_EVENTBLOCK = "DELETE_BROADCAST_EVENTBLOCK",
  MENU_BTN_ADD_NUMBER_PARAM = "AddNumberParam",
  MENU_BTN_ADD_STRING_PARAM = "AddStringParam",
  MENU_BTN_ADD_DESC_PARAM = "AddDescParam",
  MENU_BTN_DELETE_PARAM = "DeleteParam"
}
AIDefine.BtreeParamType = {
  Val = 1,
  GetValueFun = 2,
  SetValueFun = 3,
  Enum = 4
}
AIDefine.AISearchResultType = {
  CodeBlock = 1,
  CodeBlockSelector = 2,
  EnumSelector = 3
}
AIDefine.selectorEnum = {
  GoToInput = 1,
  Number = 3,
  String = 4,
  Enum = 5,
  CodeParam = 6,
  MatSelect = 8,
  Broadcast = 11,
  VarLib = 12,
  Search = 999
}
AIDefine.selectorResource = {
  block = 1,
  item = 2,
  Projectile = 3,
  creature = 4,
  buff = 5,
  motion = 6,
  effect = 7,
  music = 8,
  equip = 9,
  color = 11,
  model = 12,
  priture = 15,
  qqmisuc = 17,
  broadcast = 21
}
AIDefine.VarDatacfg = {
  [1018] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = false,
    checktype = 17,
    datatype = "BTDataType.Player",
    valtype = "player"
  },
  [1019] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = true,
    checktype = 18,
    datatype = "BTDataType.ArrayPlayer",
    valtype = "arrayplayer"
  },
  [1031] = {
    sortid = 4,
    titleIdx = 5,
    isgroup = false,
    checktype = 30,
    datatype = "BTDataType.Object",
    valtype = "object"
  },
  [1033] = {
    sortid = 4,
    titleIdx = 5,
    isgroup = true,
    checktype = 32,
    datatype = "BTDataType.ArrayObject",
    valtype = "arrayobject"
  },
  [1025] = {
    sortid = 5,
    titleIdx = 10,
    isgroup = false,
    checktype = 24,
    datatype = "BTDataType.BlockType",
    valtype = "blocktype"
  },
  [1067] = {
    sortid = 5,
    titleIdx = 10,
    isgroup = true,
    checktype = 66,
    datatype = "BTDataType.ArrayBlockType",
    valtype = "arrayblocktype"
  },
  [1028] = {
    sortid = 6,
    titleIdx = 11,
    isgroup = false,
    checktype = 27,
    datatype = "BTDataType.ItemType",
    valtype = "itemtype"
  },
  [1068] = {
    sortid = 6,
    titleIdx = 11,
    isgroup = true,
    checktype = 67,
    datatype = "BTDataType.ArrayItemType",
    valtype = "arrayitemtype"
  },
  [1040] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = false,
    checktype = 39,
    datatype = "BTDataType.Timer",
    valtype = "timer"
  },
  [1070] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = true,
    checktype = 69,
    datatype = "BTDataType.ArrayTimer",
    valtype = "arraytimer"
  },
  [1045] = {
    sortid = 14,
    titleIdx = 13,
    isgroup = false,
    checktype = 44,
    datatype = "BTDataType.EffectType",
    valtype = "effecttype"
  },
  [1071] = {
    sortid = 14,
    titleIdx = 13,
    isgroup = true,
    checktype = 70,
    datatype = "BTDataType.ArrayEffectType",
    valtype = "arrayeffecttype"
  },
  [1001] = {
    sortid = 21,
    titleIdx = 7,
    isgroup = false,
    checktype = 2,
    datatype = "BTDataType.Area",
    valtype = "area"
  },
  [1063] = {
    sortid = 21,
    titleIdx = 7,
    isgroup = true,
    checktype = 62,
    datatype = "BTDataType.ArrayArea",
    valtype = "arrayarea"
  },
  [1002] = {
    sortid = 22,
    titleIdx = 6,
    isgroup = false,
    checktype = 3,
    datatype = "BTDataType.Vector3",
    valtype = "vector3"
  },
  [1062] = {
    sortid = 22,
    titleIdx = 6,
    isgroup = true,
    checktype = 61,
    datatype = "BTDataType.ArrayVector3",
    valtype = "arrayvector3"
  },
  [1005] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = false,
    checktype = 6,
    datatype = "BTDataType.Number",
    valtype = "number"
  },
  [1064] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = true,
    checktype = 63,
    datatype = "BTDataType.ArrayNumber",
    valtype = "arraynumber"
  },
  [1010] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = false,
    checktype = 11,
    datatype = "BTDataType.String",
    valtype = "string"
  },
  [1065] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = true,
    checktype = 64,
    datatype = "BTDataType.ArrayString",
    valtype = "arraystring"
  },
  [1014] = {
    sortid = 25,
    titleIdx = 8,
    isgroup = false,
    checktype = 13,
    datatype = "BTDataType.Bool",
    valtype = "boolean"
  },
  [1066] = {
    sortid = 25,
    titleIdx = 8,
    isgroup = true,
    checktype = 65,
    datatype = "BTDataType.ArrayBool",
    valtype = "arraybool"
  },
  [1032] = {
    sortid = 26,
    titleIdx = 9,
    isgroup = false,
    checktype = 31,
    datatype = "BTDataType.ActorType",
    valtype = "actortype"
  },
  [1069] = {
    sortid = 26,
    titleIdx = 9,
    isgroup = true,
    checktype = 68,
    datatype = "BTDataType.ArrayActorType",
    valtype = "arrayactortype"
  },
  [1048] = {
    sortid = 30,
    titleIdx = 3,
    isgroup = false,
    checktype = 47,
    datatype = "BTDataType.Object",
    valtype = "object"
  },
  [1201] = {
    sortid = 30,
    titleIdx = 3,
    isgroup = true,
    checktype = 201,
    datatype = "BTDataType.ArrayObject",
    valtype = "arrayobject"
  },
  [1106] = {
    sortid = 31,
    titleIdx = 3,
    isgroup = false,
    checktype = 105,
    datatype = "BTDataType.Object",
    valtype = "object"
  }
}
AIDefine.BTDataType = {
  Idle = BTLuaDataType_Idle,
  Bool = BTLuaDataType_Bool,
  Number = BTLuaDataType_Number,
  String = BTLuaDataType_String,
  Vector3 = BTLuaDataType_Vector3,
  ArrayNumber = BTLuaDataType_ArrayNumber,
  Object = BTLuaDataType_Object,
  Item = BTLuaDataType_Item,
  ArrayItem = BTLuaDataType_ArrayItem,
  ArrayObject = BTLuaDataType_ArrayObject,
  ArrayString = BTLuaDataType_ArrayString,
  Player = BTLuaDataType_Player,
  ArrayPlayer = BTLuaDataType_ArrayPlayer,
  ArrayVector3 = BTLuaDataType_ArrayVector3,
  Area = BTLuaDataType_Area,
  ArrayArea = BTLuaDataType_ArrayArea,
  ArrayBool = BTLuaDataType_ArrayBool,
  ActorType = BTLuaDataType_ActorType,
  ArrayActorType = BTLuaDataType_ArrayActorType,
  BlockType = BTLuaDataType_BlockType,
  ArrayBlockType = BTLuaDataType_ArrayBlockType,
  ItemType = BTLuaDataType_ItemType,
  ArrayItemType = BTLuaDataType_ArrayItemType,
  EffectType = BTLuaDataType_EffectType,
  ArrayEffectType = BTLuaDataType_ArrayEffectType,
  Timer = BTLuaDataType_Timer,
  ArrayTimer = BTLuaDataType_ArrayTimer
}
