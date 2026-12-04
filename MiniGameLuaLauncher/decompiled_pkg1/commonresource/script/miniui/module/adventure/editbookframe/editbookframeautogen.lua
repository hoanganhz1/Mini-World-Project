local EditBookFrameAutoGen = Class("EditBookFrameAutoGen", ClassList.MiniUICommonNodeClass)
local EditBookFrameCtrl, EditBookFrameModel, EditBookFrameView = GetInst("MiniUIManager"):GetMVC("EditBookFrameAutoGen")

function EditBookFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("EditBookFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
  self.ctrl.type = 1
  self.ctrl.SelectListTable = {}
  self.ctrl.MakeListTable = {}
  self.ctrl.DisListTable = {}
  self.ctrl.view.widgets.SelectList:setNumItems(37)
  self.ctrl.view.widgets.MakeList:setNumItems(12)
  self.ctrl.view.widgets.DisList:setNumItems(12)
  self.ctrl:SetIcon(self.ctrl.view.root:getChildByPath("gp_Left.icon_BookShow"), 11803)
  self.ctrl:InitUIStr()
  self.ctrl:InitAll(self.ctrl.type)
end

function EditBookFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function EditBookFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function EditBookFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function EditBookFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CloseBTN, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("EditBookFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.LUBTN, UIEventType_Click, function(obj, context)
    self:InitRightMake()
    if AccountManager then
      self.view.widgets.NameInput:setText(GetS(6984, AccountManager:getNickName()))
      self.view.widgets.AuhorInput:setText(AccountManager:getNickName())
      self.view.widgets.DescInput:setText(GetS(10646))
    end
    self.type = 1
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.LDBTN, UIEventType_Click, function(obj, context)
    self:InitRightDis()
    self.type = 2
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.SelectList, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    self:MoveToContainer(item)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.SelectList, "GList.itemRenderer", function(comp, idx, obj)
    local item = tolua.cast(obj, "miniui.GComponent")
    item:setCustomData(idx)
    self.SelectListTable[idx] = obj
    if idx == 36 then
      obj:setVisible(false)
    end
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
      self.TimeSelectList = GetInst("MiniUIScheduler"):regGloabel(function()
        local iobj = tolua.cast(obj, "miniui.GComponent")
        local itemindex = iobj:getCustomData()
        if itemindex == -1 then
          return
        end
        local item = ClientBackpack:getGridItem(itemindex)
        if 0 < item then
          local param = {
            id = item,
            index = itemindex,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          if not GetClientInfo():isPC() then
            param.isOutSideCall = true
          end
          SetNewTips(param)
        end
      end, 0.5, 0)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
      if not self.isAltKeyDown then
        HideMTipsInfo()
      end
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
        GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      end
      if self.TimeSelectList then
        GetInst("MiniUIScheduler"):unreg(self.TimeSelectList)
        self.TimeSelectList = nil
      end
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MakeBTN, UIEventType_Click, function(obj, context)
    self:MakeBTN_Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MakeList, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    self:ReMoveFromContainer(item)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.MakeList, "GList.itemRenderer", function(comp, idx, obj)
    local item = tolua.cast(obj, "miniui.GComponent")
    item:setCustomData(idx)
    self.MakeListTable[idx] = obj
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
      self.TimeMakeList = GetInst("MiniUIScheduler"):regGloabel(function()
        local item = ClientBackpack:getGridItem(idx + 1 - 1 + EDITBOOK_START_INDEX)
        if 0 < item then
          local param = {
            id = item,
            index = idx + 1 - 1 + EDITBOOK_START_INDEX,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          if not GetClientInfo():isPC() then
            param.isOutSideCall = true
          end
          SetNewTips(param)
        end
      end, 0.5, 0)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
      if not self.isAltKeyDown then
        HideMTipsInfo()
      end
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
        GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      end
      if self.TimeMakeList then
        GetInst("MiniUIScheduler"):unreg(self.TimeMakeList)
        self.TimeMakeList = nil
      end
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ReMake, UIEventType_Click, function(obj, context)
    self:Reset_Click(self.type)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.DisList, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    self:ReMoveFromContainer(item)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.DisList, "GList.itemRenderer", function(comp, idx, obj)
    local item = tolua.cast(obj, "miniui.GComponent")
    item:setCustomData(idx)
    self.DisListTable[idx] = obj
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
      self.TimeDisList = GetInst("MiniUIScheduler"):regGloabel(function()
        local item = ClientBackpack:getGridItem(idx + 14 - 1 + EDITBOOK_START_INDEX)
        if 0 < item then
          local param = {
            id = item,
            index = idx + 14 - 1 + EDITBOOK_START_INDEX,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          if not GetClientInfo():isPC() then
            param.isOutSideCall = true
          end
          SetNewTips(param)
        end
      end, 0.5, 0)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
      if not self.isAltKeyDown then
        HideMTipsInfo()
      end
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
        GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      end
      if self.TimeDisList then
        GetInst("MiniUIScheduler"):unreg(self.TimeDisList)
        self.TimeDisList = nil
      end
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.DisBTN, UIEventType_Click, function(obj, context)
    self:DisBTN_Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ReDis, UIEventType_Click, function(obj, context)
    self:Reset_Click(self.type)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MakeResult, UIEventType_Click, function(obj, context)
    self:MakeResult_Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MakeResult, UIEventType_RollOver, function(obj, context)
    self.TimeMakeResult = GetInst("MiniUIScheduler"):regGloabel(function()
      local item = ClientBackpack:getGridItem(12 + EDITBOOK_START_INDEX)
      if 0 < item then
        local param = {
          id = item,
          index = 12 + EDITBOOK_START_INDEX,
          isOutSideCall = false,
          mousePx = 0,
          mousePy = 0
        }
        if not GetClientInfo():isPC() then
          param.isOutSideCall = true
        end
        SetNewTips(param)
      end
    end, 0.5, 0)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MakeResult, UIEventType_RollOut, function(obj, context)
    if not self.isAltKeyDown then
      HideMTipsInfo()
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
    if self.TimeMakeResult then
      GetInst("MiniUIScheduler"):unreg(self.TimeMakeResult)
      self.TimeMakeResult = nil
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.DisInput, UIEventType_Click, function(obj, context)
    self:DisInput_Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.DisInput, UIEventType_RollOver, function(obj, context)
    self.TimeDisInput = GetInst("MiniUIScheduler"):regGloabel(function()
      local item = ClientBackpack:getGridItem(25 + EDITBOOK_START_INDEX)
      if 0 < item then
        local param = {
          id = item,
          index = 25 + EDITBOOK_START_INDEX,
          isOutSideCall = false,
          mousePx = 0,
          mousePy = 0
        }
        if not GetClientInfo():isPC() then
          param.isOutSideCall = true
        end
        SetNewTips(param)
      end
    end, 0.5, 0)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.DisInput, UIEventType_RollOut, function(obj, context)
    if not self.isAltKeyDown then
      HideMTipsInfo()
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
    if self.TimeDisInput then
      GetInst("MiniUIScheduler"):unreg(self.TimeDisInput)
      self.TimeDisInput = nil
    end
  end)
end

function EditBookFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.CloseBTN = self.root:getChildByPath("gp_title.btn_close")
  self.widgets.LUBTN = self.root:getChild("btn_LU")
  self.widgets.LDBTN = self.root:getChild("btn_LD")
  self.widgets.SelectList = self.root:getChildByPath("gp_Left.list_Select")
  self.widgets.MakeBTN = self.root:getChildByPath("gp_Make.btn_Make")
  self.widgets.MakeList = self.root:getChildByPath("gp_Make.list_Make")
  self.widgets.ReMake = self.root:getChildByPath("gp_Make.btn_MakeRe")
  self.widgets.DisList = self.root:getChildByPath("gp_Dis.list_Dis")
  self.widgets.DisBTN = self.root:getChildByPath("gp_Dis.btn_Dis")
  self.widgets.ReDis = self.root:getChildByPath("gp_Dis.btn_MakeRe")
  self.widgets.Left = self.root:getChild("gp_Left")
  self.widgets.Make = self.root:getChild("gp_Make")
  self.widgets.Dis = self.root:getChild("gp_Dis")
  self.widgets.NameInput = self.root:getChildByPath("gp_Left.rbl_BookName")
  self.widgets.AuhorInput = self.root:getChildByPath("gp_Left.rbl_BookAuthor")
  self.widgets.DescInput = self.root:getChildByPath("gp_Left.rbl_BookDesc")
  self.widgets.MakeResult = self.root:getChildByPath("gp_Make.gp_MakeResult")
  self.widgets.DisInput = self.root:getChildByPath("gp_Dis.gp_DisInput")
end

function EditBookFrameCtrl:InitAll(type)
  self:InitLeft(type)
  if type == 1 then
    self:InitRightMake()
  else
    self:InitRightDis()
  end
end

function EditBookFrameCtrl:InitUIStr()
  self.view.widgets.LUBTN:getChild("lbl_Text"):setText(GetS(6980))
  self.view.widgets.LDBTN:getChild("lbl_Text"):setText(GetS(6976))
  if AccountManager then
    self.view.widgets.NameInput:setText(GetS(6984, AccountManager:getNickName()))
    self.view.widgets.AuhorInput:setText(AccountManager:getNickName())
    self.view.widgets.DescInput:setText(GetS(10646))
  end
end

function EditBookFrameCtrl:InitLeft(type)
  for k, v in pairs(self.SelectListTable) do
    v:setCustomData(-1)
  end
end

function EditBookFrameCtrl:InitRightMake()
  self.view.widgets.LUBTN:getController("editLeftCtrl"):setSelectedIndex(1)
  self.view.widgets.Make:setVisible(true)
  self.view.widgets.LDBTN:getController("editLeftCtrl"):setSelectedIndex(0)
  self.view.widgets.Dis:setVisible(false)
  self.view.widgets.Left:getChild("lbl_Select"):setText(GetS(21725))
  self.view.widgets.NameInput:setTouchable(true)
  self.view.widgets.AuhorInput:setTouchable(true)
  self.view.widgets.DescInput:setTouchable(true)
  self:SetInitIcon(self.SelectListTable)
  self:SetInitIcon(self.MakeListTable)
  local AllitemTable = {}
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local index = i - 1 + ClientBackpack:getShortcutStartIndex()
    local grid = ClientBackpack:index2Grid(index)
    local itemtable = {}
    local itemId = grid:getItemID()
    if itemId == 11806 then
      itemtable.id = itemId
      itemtable.index = index
      local letterData = ClientBackpack:getGridUserdataStr(index)
      if letterData == nil or string.len(letterData) == 0 then
        itemtable.title = ""
      else
        local uin, authorname, title, context = LettersParse(letterData)
        itemtable.title = title
        table.insert(AllitemTable, itemtable)
      end
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local index = i - 1 + BACKPACK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    local itemtable = {}
    if itemId == 11806 then
      itemtable.id = itemId
      itemtable.index = index
      local letterData = ClientBackpack:getGridUserdataStr(index)
      if letterData == nil or string.len(letterData) == 0 then
        itemtable.title = ""
      else
        local uin, authorname, title, context = LettersParse(letterData)
        itemtable.title = title
        table.insert(AllitemTable, itemtable)
      end
    end
  end
  local index = 0
  for k, v in pairs(AllitemTable) do
    local obj = self.SelectListTable[index]
    self:SetIcon(obj, 11804)
    obj:getChild("icon"):setVisible(true)
    obj:getChild("lbl_name"):setText(self:ClicpText(v.title))
    obj:setCustomData(v.index)
    index = index + 1
  end
  AllitemTable = {}
  for i = 1, 12 do
    local index = i - 1 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    local itemtable = {}
    if itemId == 11806 then
      itemtable.id = itemId
      itemtable.index = index
      local letterData = ClientBackpack:getGridUserdataStr(index)
      if letterData == nil or string.len(letterData) == 0 then
        itemtable.title = ""
      else
        local uin, authorname, title, context = LettersParse(letterData)
        itemtable.title = title
        table.insert(AllitemTable, itemtable)
      end
    end
    local index = 0
    for k, v in pairs(AllitemTable) do
      local obj = self.MakeListTable[index]
      self:SetIcon(obj, 11804)
      obj:getChild("icon"):setVisible(true)
      obj:getChild("lbl_name"):setText(self:ClicpText(v.title))
      obj:setCustomData(v.index)
      index = index + 1
    end
  end
  local bookIndex1 = 12 + EDITBOOK_START_INDEX
  local grid1 = ClientBackpack:index2Grid(bookIndex1)
  local itemId = grid1:getItemID()
  if itemId == 11803 then
    self:SetIcon(self.view.widgets.MakeResult, 11803)
    local bookData = self:ParseBookData(grid1)
    if bookData and type(bookData) == "table" and bookData.title then
      self.view.widgets.MakeResult:getChild("lbl_name"):setText(bookData.title)
    end
  else
    self.view.widgets.MakeResult:getChild("icon"):setVisible(false)
    self.view.widgets.MakeResult:getChild("lbl_name"):setText("")
  end
end

function EditBookFrameCtrl:InitLetter()
end

function EditBookFrameCtrl:InitRightDis()
  self.view.widgets.LUBTN:getController("editLeftCtrl"):setSelectedIndex(0)
  self.view.widgets.Make:setVisible(false)
  self.view.widgets.LDBTN:getController("editLeftCtrl"):setSelectedIndex(1)
  self.view.widgets.Dis:setVisible(true)
  self.view.widgets.Left:getChild("lbl_Select"):setText(GetS(21726))
  self.view.widgets.NameInput:setTouchable(false)
  self.view.widgets.AuhorInput:setTouchable(false)
  self.view.widgets.DescInput:setTouchable(false)
  self.view.widgets.NameInput:setText("")
  self.view.widgets.AuhorInput:setText("")
  self.view.widgets.DescInput:setText("")
  self:SetInitIcon(self.SelectListTable)
  self:SetInitIcon(self.DisListTable)
  local AllitemTable = {}
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local index = i - 1 + ClientBackpack:getShortcutStartIndex()
    local grid = ClientBackpack:index2Grid(index)
    local itemtable = {}
    local itemId = grid:getItemID()
    if itemId == 11803 then
      itemtable.id = itemId
      itemtable.index = index
      local letterData = ClientBackpack:getGridUserdataStr(index)
      if letterData == nil or string.len(letterData) == 0 then
        itemtable.title = ""
      else
        local uin, authorname, title, context = LettersParse(letterData)
        itemtable.title = title
        table.insert(AllitemTable, itemtable)
      end
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local index = i - 1 + BACKPACK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    local itemtable = {}
    if itemId == 11803 then
      itemtable.id = itemId
      itemtable.index = index
      local letterData = ClientBackpack:getGridUserdataStr(index)
      if letterData == nil or string.len(letterData) == 0 then
        itemtable.title = ""
      else
        local uin, authorname, title, context = LettersParse(letterData)
        itemtable.title = title
        table.insert(AllitemTable, itemtable)
      end
    end
  end
  local index = 0
  for k, v in pairs(AllitemTable) do
    local obj = self.SelectListTable[index]
    self:SetIcon(obj, v.id)
    obj:getChild("icon"):setVisible(true)
    obj:getChild("lbl_name"):setText(self:ClicpText(v.title))
    obj:setCustomData(v.index)
    index = index + 1
  end
  AllitemTable = {}
  for i = 14, 25 do
    local index = i - 1 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    local itemtable = {}
    if itemId == 11806 then
      itemtable.id = itemId
      itemtable.index = index
      local letterData = ClientBackpack:getGridUserdataStr(index)
      if letterData == nil or string.len(letterData) == 0 then
        itemtable.title = ""
      else
        local uin, authorname, title, context = LettersParse(letterData)
        itemtable.title = title
        table.insert(AllitemTable, itemtable)
      end
    end
    local index = 0
    for k, v in pairs(AllitemTable) do
      local obj = self.DisListTable[index]
      self:SetIcon(obj, 11804)
      obj:getChild("icon"):setVisible(true)
      obj:getChild("lbl_name"):setText(self:ClicpText(v.title))
      obj:setCustomData(v.index)
      index = index + 1
    end
  end
  local bookIndex1 = 25 + EDITBOOK_START_INDEX
  local grid1 = ClientBackpack:index2Grid(bookIndex1)
  local itemId = grid1:getItemID()
  if itemId == 11803 then
    self:SetIcon(self.view.widgets.DisInput, 11803)
    local bookData = self:ParseBookData(grid1)
    if bookData and type(bookData) == "table" then
      if bookData.title then
        self.view.widgets.DisInput:getChild("lbl_name"):setText(bookData.title)
      end
      if AccountManager then
        if bookData.title then
          self.view.widgets.NameInput:setText(bookData.title)
        end
        if bookData.authorname then
          self.view.widgets.AuhorInput:setText(bookData.authorname)
        end
        if bookData.context then
          self.view.widgets.DescInput:setText(bookData.context)
        end
      end
    end
  else
    self.view.widgets.DisInput:getChild("icon"):setVisible(false)
    self.view.widgets.DisInput:getChild("lbl_name"):setText("")
  end
end

function EditBookFrameCtrl:SetIcon(obj, id)
  local icon = obj:getChild("icon")
  if icon then
    icon:setVisible(true)
  end
  local tex = MiniuiGetModelIconParams(id)
  if tex then
    icon:setTexture(tex)
  else
    tex = MiniuiGetItemIconTexture(id)
    if tex then
      icon:setTexture(tex)
    end
  end
end

function EditBookFrameCtrl:SetInitIcon(listTable)
  for k, v in pairs(listTable) do
    v:getChild("icon"):setVisible(false)
    v:getChild("lbl_name"):setText("")
  end
end

function EditBookFrameCtrl:MoveToContainer(item)
  local fromIndex = item:getCustomData()
  if self.type == 1 then
    local toIndex = self:FindGridInRight(1, 12)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
    else
      ShowGameTips(GetS(21684))
    end
  else
    local toIndex = self:FindGridInRight(26, 26)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
    else
      ShowGameTips(GetS(21685))
    end
  end
  self:InitAll(self.type)
end

function EditBookFrameCtrl:ReMoveFromContainer(item)
  local fromIndex = item:getCustomData()
  local toIndex = self:FindGridInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
  if toIndex ~= -1 then
    CurMainPlayer:moveItem(fromIndex, toIndex, 1)
    SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
  else
    ShowGameTips(GetS(6995))
  end
  self:InitAll(self.type)
end

function EditBookFrameCtrl:FindGridInRight(startIndex, endIndex)
  local toIndex = -1
  for i = startIndex, endIndex do
    local index = i - 1 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == 0 then
      toIndex = index
      break
    end
  end
  return toIndex
end

function EditBookFrameCtrl:FindGridInLeft(startIndex1, startIndex2)
  local toIndex = ClientBackpack:getEmptyShortcutIndex()
  if toIndex == -1 then
    toIndex = ClientBackpack:getEmptyBagIndex()
  end
  return toIndex
end

function EditBookFrameCtrl:MakeBTN_Click()
  if self:CanEditLettersToBook() then
    local bookId = 11803
    local bookData = self:OrganizeBookData()
    CurMainPlayer:setItemWithoutLimit(bookId, EDITBOOK_START_INDEX + 12, 1, bookData)
    local GridTable = {}
    for i = 1, 12 do
      local index = i - 1 + EDITBOOK_START_INDEX
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == 11806 then
        table.insert(GridTable, index)
      end
    end
    for i = 1, #GridTable do
      CurMainPlayer:setItemWithoutLimit(0, GridTable[i], 0, "")
    end
    if AccountManager then
      self.view.widgets.NameInput:setText(GetS(6984, AccountManager:getNickName()))
      self.view.widgets.AuhorInput:setText(AccountManager:getNickName())
      self.view.widgets.DescInput:setText(GetS(10646))
    end
    ShowGameTips(GetS(21694))
    CurMainPlayer:updateTaskSysProcess(TASKSYS_BOOKMAKING)
  end
  self:InitAll(self.type)
  if AccountManager then
    self.view.widgets.NameInput:setText(GetS(6984, AccountManager:getNickName()))
    self.view.widgets.AuhorInput:setText(AccountManager:getNickName())
    self.view.widgets.DescInput:setText(GetS(10646))
  end
end

function EditBookFrameCtrl:OrganizeBookData()
  local bookData = {}
  local bookName = self.view.widgets.NameInput:getText()
  local editorName = self.view.widgets.AuhorInput:getText()
  local desc = self.view.widgets.DescInput:getText()
  bookData.uin = CurMainPlayer:getUin()
  bookData.authorname = editorName
  bookData.title = bookName
  bookData.context = desc
  bookData.multiLangName = ""
  bookData.multiLangEditor = ""
  bookData.multiLangDetails = ""
  bookData.letters = {}
  local GridTable = {}
  for i = 1, 12 do
    local index = i - 1 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == 11806 then
      table.insert(GridTable, grid)
    end
  end
  for i = 1, #GridTable do
    local aGridData = GridTable[i]:getUserdataStr()
    local aLetter = {}
    aLetter.uin, aLetter.authorname, aLetter.title, aLetter.context, aLetter.ntype, _, aLetter.changetime, aLetter.oldtitle, aLetter.oldcontext, aLetter.key = LettersParse(aGridData)
    local t = JSON:decode(aGridData)
    if t and type(t) == "table" and t.ntype and 1 == t.ntype then
      aLetter.titleMul = JSON:decode(t.title)
      aLetter.contextMul = JSON:decode(t.context)
    end
    table.insert(bookData.letters, aLetter)
  end
  bookData = JSON:encode(bookData)
  return bookData
end

function EditBookFrameCtrl:CanEditLettersToBook()
  local lettersCount = 0
  for i = 1, 12 do
    local index = i - 1 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == 11806 then
      lettersCount = lettersCount + 1
    end
  end
  if lettersCount < 2 then
    ShowGameTips(GetS(7000))
    return false
  end
  local bookName = self.view.widgets.NameInput:getText()
  local editorName = self.view.widgets.AuhorInput:getText()
  local desc = self.view.widgets.DescInput:getText()
  if bookName == "" and editorName == "" then
    ShowGameTips(GetS(6997))
    return false
  end
  if bookName == "" and editorName ~= "" then
    ShowGameTips(GetS(6999))
    return false
  end
  if bookName ~= "" and editorName == "" then
    ShowGameTips(GetS(6998))
    return false
  end
  local bookIndex1 = 12 + EDITBOOK_START_INDEX
  local grid1 = ClientBackpack:index2Grid(bookIndex1)
  local itemId = grid1:getItemID()
  if itemId == 11803 then
    ShowGameTips(GetS(6996))
    return false
  end
  local check = true
  if CheckFilterString(bookName) then
    check = false
    self.view.widgets.NameInput:setText("")
  end
  if CheckFilterString(editorName) then
    check = false
    self.view.widgets.AuhorInput:setText("")
  end
  if CheckFilterString(desc) then
    check = false
    self.view.widgets.DescInput:setText("")
  end
  if not check then
    ShowGameTips(GetS(121))
    return false
  end
  return true
end

function EditBookFrameCtrl:ParseBookData(grid)
  local bookData = JSON:decode(grid:getUserdataStr())
  return bookData
end

function EditBookFrameCtrl:ClicpText(text)
  local maxLen = 12
  if text and maxLen < string.len(text) then
    text = string.sub(text, 1, maxLen) .. "..."
  end
  return text
end

function EditBookFrameCtrl:MakeResult_Click()
  local bookIndex1 = 12 + EDITBOOK_START_INDEX
  local grid1 = ClientBackpack:index2Grid(bookIndex1)
  local itemId = grid1:getItemID()
  if itemId == 11803 then
    local fromIndex = bookIndex1
    local toIndex = self:FindGridInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
      SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
    else
      ShowGameTips(GetS(6995))
    end
  end
  self:InitAll(self.type)
end

function EditBookFrameCtrl:DisInput_Click()
  local bookIndex1 = 25 + EDITBOOK_START_INDEX
  local grid1 = ClientBackpack:index2Grid(bookIndex1)
  local itemId = grid1:getItemID()
  if itemId == 11803 then
    local fromIndex = bookIndex1
    local toIndex = self:FindGridInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
      SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
    else
      ShowGameTips(GetS(6995))
    end
  end
  self:InitAll(self.type)
end

function EditBookFrameCtrl:DisBTN_Click()
  if self:CanSplitBookToLetters() then
    local bookIndex1 = 25 + EDITBOOK_START_INDEX
    local bookGrid = ClientBackpack:index2Grid(bookIndex1)
    local bookData = self:ParseBookData(bookGrid)
    local letterId = 11806
    local letterCount = #bookData.letters
    local lettersData = bookData.letters
    for i = 1, letterCount do
      local gridIndex = 0
      for i = 14, 25 do
        local bookIndex = i - 1 + EDITBOOK_START_INDEX
        local grid = ClientBackpack:index2Grid(bookIndex)
        local itemId = grid:getItemID()
        if itemId ~= 11806 then
          gridIndex = bookIndex
          break
        end
      end
      local temp = lettersData[i]
      if temp.titleMul then
        temp.title = JSON:encode(temp.titleMul)
        temp.titleMul = nil
        temp.ntyp = 1
      end
      if temp.contextMul then
        temp.context = JSON:encode(temp.contextMul)
        temp.contextMul = nil
        temp.ntyp = 1
      end
      CurMainPlayer:setItemWithoutLimit(letterId, gridIndex, 1, JSON:encode(temp))
    end
    CurMainPlayer:setItemWithoutLimit(0, EDITBOOK_START_INDEX + 25, 0, "")
    if bookData and bookData.key then
      CurMainPlayer:removeWorldStringByKey(bookData.key, BOOK)
    end
    ShowGameTips(GetS(21695))
    CurMainPlayer:updateTaskSysProcess(TASKSYS_BOOKOVERLY)
  end
  self:InitAll(self.type)
end

function EditBookFrameCtrl:CanSplitBookToLetters()
  local bookIndex1 = 25 + EDITBOOK_START_INDEX
  local grid1 = ClientBackpack:index2Grid(bookIndex1)
  local itemId = grid1:getItemID()
  if itemId ~= 11803 then
    ShowGameTips(GetS(6994))
    return false
  end
  local emptyGridCount = 12
  for i = 14, 25 do
    local bookIndex1 = i - 1 + EDITBOOK_START_INDEX
    local grid1 = ClientBackpack:index2Grid(bookIndex1)
    local itemId = grid1:getItemID()
    if itemId == 11806 then
      emptyGridCount = emptyGridCount - 1
    end
  end
  local bookData = self:ParseBookData(grid1)
  if emptyGridCount < #bookData.letters then
    ShowGameTips(GetS(6993))
    return false
  end
  return true
end

function EditBookFrameCtrl:Reset_Click(type)
  if type == 1 then
    local fromIndex = 12 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(fromIndex)
    local itemId = grid:getItemID()
    if itemId == 11803 then
      local toIndex = self:FindGridInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
      if toIndex ~= -1 then
        CurMainPlayer:moveItem(fromIndex, toIndex, 1)
        SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
      else
        ShowGameTips(GetS(6995))
      end
    end
    for i = 1, 12 do
      local fromIndex = i - 1 + EDITBOOK_START_INDEX
      local grid = ClientBackpack:index2Grid(fromIndex)
      local itemId = grid:getItemID()
      if itemId == 11806 then
        local toIndex = self:FindGridInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
        if toIndex ~= -1 then
          CurMainPlayer:moveItem(fromIndex, toIndex, 1)
          SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
        else
          ShowGameTips(GetS(6995))
        end
      end
    end
  else
    local fromIndex = 25 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(fromIndex)
    local itemId = grid:getItemID()
    if itemId == 11803 then
      local toIndex = self:FindGridInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
      if toIndex ~= -1 then
        CurMainPlayer:moveItem(fromIndex, toIndex, 1)
        SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
      else
        ShowGameTips(GetS(6995))
      end
    end
    for i = 14, 25 do
      local fromIndex = i - 1 + EDITBOOK_START_INDEX
      local grid = ClientBackpack:index2Grid(fromIndex)
      local itemId = grid:getItemID()
      if itemId == 11806 then
        local toIndex = self:FindGridInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
        if toIndex ~= -1 then
          CurMainPlayer:moveItem(fromIndex, toIndex, 1)
          SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
        else
          ShowGameTips(GetS(6995))
        end
      end
    end
  end
  self:InitAll(self.type)
end
