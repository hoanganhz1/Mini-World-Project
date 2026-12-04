local VisualCodeFieldFnParam = ClassEx("VisualCodeFieldFnParam", ClassList.VisualCodeScriptNode)

function VisualCodeFieldFnParam:Init(data)
  self:CreateNode(self.cfg)
  self:InitUiNode()
end

function VisualCodeFieldFnParam:OnExit()
end

function VisualCodeFieldFnParam:MergeWith()
  return false
end

function VisualCodeFieldFnParam:CreateNode(cfg)
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.uiNode = UIPackage:createObject("ugc_visualcode", "functionParam")
  self.bgStroke = self.uiNode:getChild("bgStroke")
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.lable = GBasicTextField:create()
  self.lable:setFontSize(20)
  self.lable:setColor({
    r = 255,
    g = 255,
    b = 255
  })
  self.lable:setPivot(0.5, 0.5, true)
  self.uiNode:addChild(self.lable)
  self.bgStroke:setPosition(0, 0)
  if cfg.type == VCFieldType.LabelValue then
    self.bgStroke:setIcon("ui://ugc_visualcode/param_var_line")
  elseif cfg.type == VCFieldType.LabelBoolean then
    self.bgStroke:setIcon("ui://ugc_visualcode/param_bool_line")
  end
  local data = GetInst("VisualCodeDataManager"):GetParamInfo(cfg.paramid, cfg.valuetype, cfg.value)
  self.value = data.desc
  self:SetText(data.desc)
end

function VisualCodeFieldFnParam:SetText(text)
  self.lable:setText(text)
  local size = self.lable:getSize()
  local height = 42
  local width = size.width + 34
  self:SetSize(width, height)
  self.lable:setPosition(width / 2, height / 2)
  self.bgStroke:setSize(width, height)
end

function VisualCodeFieldFnParam:SetParentColor(color, strokeColor)
  if color and self.ownerType == VSBlockType.Function then
    self.bgStroke:setColor(color)
  end
end

function VisualCodeFieldFnParam:SetOwner(owner)
  self.owner = owner
  if owner and owner.GetBlockType then
    self.ownerType = owner:GetBlockType()
    if self.ownerType == VSBlockType.Function then
      if self.cfg.type == VCFieldType.LabelValue then
        self.bgStroke:setIcon("ui://ugc_visualcode/param_var")
      elseif self.cfg.type == VCFieldType.LabelBoolean then
        self.bgStroke:setIcon("ui://ugc_visualcode/param_bool")
      end
    end
  end
end

function VisualCodeFieldFnParam:PickUp()
  local menuType
  if self.owner then
    menuType = self.owner:GetMenuType()
  end
  local cfg
  if self.cfg.name == VCBlockName.EventArg and type(self.cfg.value) == "number" then
    cfg = GetInst("VCBlockCfgMgr"):GetBlocDataByID(self.cfg.value)
  end
  if cfg == nil then
    cfg = GetInst("VCFunctionMgr"):FunctionArgCfgToBlockCfg(self.cfg, self.value, menuType)
  end
  local luaNode = GetInst("VisualCodeCreater"):CreateNode(nil, cfg)
  luaNode:SetBaseCfg(cfg)
  luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
  return luaNode
end
