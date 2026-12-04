local UIEditorCombobox = ClassEx("UIEditorCombobox", ClassList.UIEditorBaseNode)

function UIEditorCombobox:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorCombobox:initData(param)
  self.parent = param.parent
  self._editorInfo = GetInst("UIEditorInfo")
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self._multNode = self._model:GetMultNode()
  self.tipsTypeDef = {
    platform = 1,
    inputLimite = 2,
    enableOutline = 3,
    enableShadow = 4,
    sizeType = 5,
    sizeRelation = 6,
    posType = 7,
    horizontalRelation = 8,
    verticalRelation = 9,
    bgColor = 10,
    scale9GridType = 11
  }
  self._platformCfg = {
    {
      idx = 0,
      title = GetS(120011)
    },
    {
      idx = 1,
      title = GetS(120012)
    },
    {
      idx = 2,
      title = GetS(120013)
    }
  }
  self._inputLimiteCfg = {
    {
      idx = UGCENUM.KEYBOARDTYPE.KT_ANY,
      title = GetS(120008)
    },
    {
      idx = UGCENUM.KEYBOARDTYPE.KT_NUMERIC,
      title = GetS(120009)
    },
    {
      idx = UGCENUM.KEYBOARDTYPE.KT_LETTER,
      title = GetS(120010)
    }
  }
  self._outlineCfg = {
    {
      idx = 1,
      title = GetS(305052)
    },
    {
      idx = 2,
      title = GetS(305054)
    },
    {
      idx = 3,
      title = GetS(305053)
    }
  }
  self._shadowCfg = {
    {
      idx = 1,
      title = GetS(305052)
    },
    {
      idx = 2,
      title = GetS(305051)
    }
  }
  self._sizeTypeCfg = {
    {
      idx = 1,
      title = GetS(305075)
    },
    {
      idx = 2,
      title = GetS(305076)
    }
  }
  self._sizeRelationCfg = {
    {
      idx = 2,
      title = GetS(305076)
    },
    {
      idx = 3,
      title = GetS(305077)
    },
    {
      idx = 4,
      title = GetS(305078)
    }
  }
  self._posTypeCfg = {
    {
      idx = 1,
      title = GetS(305079)
    },
    {
      idx = 2,
      title = GetS(305080)
    }
  }
  self._horizontalRelationCfg = {
    {
      idx = 2,
      title = GetS(305082)
    },
    {
      idx = 1,
      title = GetS(305081)
    },
    {
      idx = 3,
      title = GetS(305083)
    }
  }
  self._verticalRelationCfg = {
    {
      idx = 2,
      title = GetS(305084)
    },
    {
      idx = 1,
      title = GetS(305081)
    },
    {
      idx = 3,
      title = GetS(305085)
    }
  }
  self._BgsetColorCfg = {
    {
      idx = 1,
      title = GetS(120002)
    },
    {
      idx = 2,
      title = GetS(120003)
    },
    {
      idx = 3,
      title = GetS(120004)
    }
  }
  self._scale9GridType = {
    {
      idx = 1,
      title = GetS(120015)
    },
    {
      idx = 2,
      title = GetS(305073)
    }
  }
end

function UIEditorCombobox:initUI(param)
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("Combobox")
  local tipBackground = UIPackage:createObject("UIEditor", "comboboxComp")
  tipRoot:addChild(tipBackground)
  self.rootNode = tipRoot
  local content = GComponent:create()
  content:setPosition(0, 0)
  content:setName("tipsContent")
  tipRoot:addChild(content)
  self.content = content
  self.background = tipBackground
  self.parent:addChild(tipRoot)
  self:Hotfix()
  self:registerMsg()
  self.rootNode:setVisible(false)
end

function UIEditorCombobox:SetTipsType(ty)
  self._tipsType = ty
end

function UIEditorCombobox:FilterMenu(param)
  self._tipsType = self.tipsTypeDef.platform
  local tab
  if param.isPlatform then
    tab = self._platformCfg
    self._tipsType = self.tipsTypeDef.platform
  elseif param.isInputLimite then
    tab = self._inputLimiteCfg
    self._tipsType = self.tipsTypeDef.inputLimite
  elseif param.isEnableOutline then
    tab = self._outlineCfg
    self._tipsType = self.tipsTypeDef.enableOutline
  elseif param.isEnableShadow then
    tab = self._shadowCfg
    self._tipsType = self.tipsTypeDef.enableShadow
  elseif param.isSizeType then
    tab = self._sizeTypeCfg
    self._tipsType = self.tipsTypeDef.sizeType
  elseif param.isSizeRelation then
    tab = self._sizeRelationCfg
    self._tipsType = self.tipsTypeDef.sizeRelation
  elseif param.isPosType then
    tab = self._posTypeCfg
    self._tipsType = self.tipsTypeDef.posType
  elseif param.isHorizontalRelation then
    tab = self._horizontalRelationCfg
    self._tipsType = self.tipsTypeDef.horizontalRelation
  elseif param.isVerticalRelation then
    tab = self._verticalRelationCfg
    self._tipsType = self.tipsTypeDef.verticalRelation
  elseif param.isBgColor then
    tab = self._BgsetColorCfg
    self._tipsType = self.tipsTypeDef.bgColor
  elseif param.isScale9Grid then
    tab = self._scale9GridType
    self._tipsType = self.tipsTypeDef.scale9GridType
  end
  local cfg = table.clone(tab)
  return cfg
end

function UIEditorCombobox:RefreshMenuByType(param)
  local cfg = self:FilterMenu(param)
  local posY, desPos = 0, 0
  local hasBlockDesc = false
  local children = self.content:getChildren()
  local childrenNum = #children
  for index, value in ipairs(cfg) do
    local child
    if index <= childrenNum then
      child = children[index]
    else
      child = UIPackage:createObject("UIEditor", "comboboxCompItem")
      self.content:addChild(child)
      self:AddEventListener(child, UIEventType_Click, function(context)
        self:MenuClick(child.idx)
      end)
    end
    child.idx = value.idx
    child:setVisible(true)
    child:setPosition(0, posY)
    child:setTitle(value.title)
    if index == 1 then
      child:setIcon("ui://ugc_common/btn_combobox_up")
    elseif index == #cfg then
      child:setIcon("ui://ugc_common/btn_combobox_down")
    else
      child:setIcon("ui://ugc_common/btn_combobox_center")
    end
    posY = posY + 64
  end
  for i = #cfg + 1, childrenNum do
    children[i]:setVisible(false)
  end
  self.background:setHeight(64 * #cfg)
end

function UIEditorCombobox:MenuClick(idx)
  if self._tipsType == self.tipsTypeDef.platform then
    self:ClickPlatform(idx)
  elseif self._tipsType == self.tipsTypeDef.inputLimite then
    self:ClickInputLimiteSet(idx)
  elseif self._tipsType == self.tipsTypeDef.enableOutline then
    self:ClickEnableOutline(idx)
  elseif self._tipsType == self.tipsTypeDef.enableShadow then
    self:ClickEnableShadow(idx)
  elseif self._tipsType == self.tipsTypeDef.sizeType then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_type_ctl, idx)
  elseif self._tipsType == self.tipsTypeDef.sizeRelation then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_type_ctl, idx)
  elseif self._tipsType == self.tipsTypeDef.posType then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_type_ctl, idx)
  elseif self._tipsType == self.tipsTypeDef.horizontalRelation then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_horizontal_ctl, idx)
  elseif self._tipsType == self.tipsTypeDef.verticalRelation then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_vertical_ctl, idx)
  elseif self._tipsType == self.tipsTypeDef.bgColor then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_layer_color, idx)
  elseif self._tipsType == self.tipsTypeDef.scale9GridType then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_select_scale9Grid_result, idx)
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
end

function UIEditorCombobox:ClickPlatform(idx)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_platform_show, idx)
end

function UIEditorCombobox:ClickInputLimiteSet(keyboardType)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_keyboardtype_ctl, keyboardType)
end

function UIEditorCombobox:ClickEnableOutline(idx)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_select_outline_result, idx)
end

function UIEditorCombobox:ClickEnableShadow(idx)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_select_shadow_result, idx)
end

function UIEditorCombobox:Show(param)
  self:RefreshMenuByType(param)
  local pos = param.pos
  local size = self.background:getSize()
  local winSize = GRoot:getInstance():getSize()
  local setPos = {
    x = pos.x,
    y = pos.y
  }
  setPos.x = setPos.x - self.background:getWidth()
  if setPos.y + size.height > winSize.height then
    setPos.y = winSize.height - size.height
  end
  self.rootNode:setPosition(setPos.x, setPos.y)
  self.rootNode:setVisible(true)
end

function UIEditorCombobox:Hide()
  self.rootNode:setVisible(false)
end

function UIEditorCombobox:DoMsgHandler()
  local switch = {}
  return switch
end
