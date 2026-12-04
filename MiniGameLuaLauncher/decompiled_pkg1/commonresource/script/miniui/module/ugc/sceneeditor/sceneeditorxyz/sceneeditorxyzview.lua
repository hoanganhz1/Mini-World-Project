local SceneEditorXyzView = Class("SceneEditorXyzView")

function SceneEditorXyzView:Create(param)
  return ClassList.SceneEditorXyzView.new(param)
end

function SceneEditorXyzView:Init(param)
  self.root = param.root
end

function SceneEditorXyzView:InitView()
  self.widgets = {}
  local ctrl = GetInst("MiniUIManager"):GetCtrl("TopTipLayer")
  if not ctrl then
    self.root:setVisible(false)
    return false
  end
  local adsorbRoot = self.root:getChild("adsorb")
  self.widgets.adsorbPop = ctrl.view.widgets.adsorbPop
  self.widgets.popBtn = adsorbRoot:getChild("btn")
  self.widgets.adsorbBtn1 = self.widgets.adsorbPop:getChild("mode1")
  self.widgets.adsorbBtn2 = self.widgets.adsorbPop:getChild("mode2")
  self.widgets.adsorbBtn3 = self.widgets.adsorbPop:getChild("mode3")
  local valueCom = self.root:getChild("valueCom")
  self.widgets.modeIcon = valueCom:getChild("modeIcon")
  self.widgets.modeText = valueCom:getChild("modeText")
  self.widgets.popArrow = valueCom:getChild("arrow")
  self.widgets.axleText = valueCom:getChild("axleText")
  self.widgets.axleBtn = valueCom:getChild("axleBtn")
  self.widgets.addBtn = valueCom:getChild("addBtn")
  self.widgets.reduceBtn = valueCom:getChild("reduceBtn")
  self.widgets.valueText = valueCom:getChild("valueText")
  self.widgets.modeChangeBtn = valueCom:getChild("modeChangeBtn")
  self.widgets.modeList = ctrl.view.widgets.xyzModeList
  self.widgets.modeListRoot = self.widgets.modeList:getChild("list")
  self.xzyModeCfg = {
    [SceneEditorUIDef.xyzOpType.pos] = {
      {
        text = GetS(307064),
        icon = "1_1",
        mode = SceneEditorUIDef.xyzOpMode.pos_global
      },
      {
        text = GetS(307065),
        icon = "1_2",
        mode = SceneEditorUIDef.xyzOpMode.pos_local
      }
    },
    [SceneEditorUIDef.xyzOpType.rotate] = {
      {
        text = GetS(307066),
        icon = "2_1",
        mode = SceneEditorUIDef.xyzOpMode.rotate_free
      },
      {
        text = GetS(307067),
        icon = "2_2",
        mode = SceneEditorUIDef.xyzOpMode.rotate_15_one_step
      },
      {
        text = GetS(307068),
        icon = "2_3",
        mode = SceneEditorUIDef.xyzOpMode.rotate_90_one_step
      }
    },
    [SceneEditorUIDef.xyzOpType.scale] = {
      {
        text = GetS(307066),
        icon = "3_1",
        mode = SceneEditorUIDef.xyzOpMode.scale_free
      },
      {
        text = GetS(307070),
        icon = "3_2",
        mode = SceneEditorUIDef.xyzOpMode.scale_xy
      },
      {
        text = GetS(307071),
        icon = "3_3",
        mode = SceneEditorUIDef.xyzOpMode.scale_xz
      },
      {
        text = GetS(307072),
        icon = "3_4",
        mode = SceneEditorUIDef.xyzOpMode.scale_yz
      },
      {
        text = GetS(307069),
        icon = "3_5",
        mode = SceneEditorUIDef.xyzOpMode.scale_xyz_equal
      }
    }
  }
  return true
end

function SceneEditorXyzView:RefreshOpType(opType, curMode)
  local cc = self.root:getController("c1")
  if opType == SceneEditorUIDef.xyzOpType.pos then
    cc:setSelectedIndex(0)
  else
    cc:setSelectedIndex(1)
  end
  self.opType = opType
  curMode = curMode or self.xzyModeCfg[opType][1].mode
  self:RefreshModeList(opType, curMode)
  self:RefreshMode(opType, curMode)
end

function SceneEditorXyzView:RefreshMode(opType, curMode)
  local tmpCfg
  for i = 1, #self.xzyModeCfg[opType] do
    if self.xzyModeCfg[opType][i].mode == curMode then
      tmpCfg = self.xzyModeCfg[opType][i]
      break
    end
  end
  if not tmpCfg then
    return
  end
  self.widgets.modeIcon:setIcon("ui://ugc_sceneeditor/mode" .. tmpCfg.icon)
  self.widgets.modeText:setText(tmpCfg.text)
end

function SceneEditorXyzView:RefreshModeList(opType, curMode)
  local cfg = self.xzyModeCfg
  local needCount = #cfg[opType]
  local children = self.widgets.modeListRoot:getChildren()
  local childCount = #children
  local posY = 8
  local count = math.max(needCount, childCount)
  for i = 1, count do
    if i > needCount then
      children[i]:setVisible(false)
    else
      if i > childCount then
        local newChild = UIPackage:createObject("ugc_sceneeditor", "modeBtn")
        self.widgets.modeListRoot:addChild(newChild)
        table.insert(children, newChild)
      end
      local tmpCfg = cfg[opType][i]
      local tmpChild = children[i]
      tmpChild:setVisible(true)
      tmpChild:setTitle(tmpCfg.text)
      tmpChild:setSelected(tmpCfg.mode == curMode)
      tmpChild:setIcon("ui://ugc_sceneeditor/mode" .. tmpCfg.icon)
      tmpChild:setCustomData(tmpCfg.mode)
      tmpChild:setPosition(8, posY)
      posY = posY + 56
    end
  end
  self.widgets.modeList:setHeight(30 + needCount * 56)
end

function SceneEditorXyzView:RefreshAxle(xyzFlg)
  if not xyzFlg then
    return
  end
  if xyzFlg == "X" then
    self.widgets.axleText:setColor({
      r = 255,
      g = 107,
      b = 87
    })
  elseif xyzFlg == "Y" then
    self.widgets.axleText:setColor({
      r = 66,
      g = 219,
      b = 87
    })
  elseif xyzFlg == "Z" then
    self.widgets.axleText:setColor({
      r = 51,
      g = 145,
      b = 255
    })
  end
  self.widgets.axleText:setText(tostring(xyzFlg))
end

function SceneEditorXyzView:RefreshValue(value)
  self.widgets.valueText:setText(value)
end

function SceneEditorXyzView:PopMode(opType, curMode)
  local cfg = self.xzyModeCfg
  curMode = curMode or cfg[opType][1].mode
  local children = self.widgets.modeListRoot:getChildren()
  local needCount = #cfg[opType]
  for i = 1, needCount do
    local tmpCfg = cfg[opType][i]
    local tmpChild = children[i]
    tmpChild:setSelected(tmpCfg.mode == curMode)
  end
  self.widgets.modeList:setVisible(true)
  self.widgets.adsorbPop:setVisible(false)
  self.widgets.popArrow:setIcon("ui://ugc_sceneeditor/arrow_close")
  local pos = self.widgets.modeChangeBtn:localToGlobal({x = 60, y = -9})
  self.widgets.modeList:setPosition(pos.x, pos.y)
end

function SceneEditorXyzView:CloseMode()
  self.widgets.popArrow:setIcon("ui://ugc_sceneeditor/arrow_open")
  self.widgets.modeList:setVisible(false)
end

function SceneEditorXyzView:IsPopMode()
  return self.widgets.modeList:isVisible()
end

function SceneEditorXyzView:RefreshAdsorbModes(curMode)
  curMode = curMode or SceneEditorUIDef.adsorbMode.free
  local cfg = {
    self.widgets.adsorbBtn1,
    self.widgets.adsorbBtn2,
    self.widgets.adsorbBtn3
  }
  for key, value in ipairs(cfg) do
    value:setSelected(key == curMode)
  end
end

function SceneEditorXyzView:PopAdsorb(curMode)
  self.widgets.adsorbPop:setVisible(true)
  self:RefreshAdsorbModes(curMode)
  self.widgets.modeList:setVisible(false)
  local pos = self.widgets.popBtn:localToGlobal({x = 32, y = 0})
  self.widgets.adsorbPop:setPosition(pos.x, pos.y)
end

function SceneEditorXyzView:CloseAdsorbMode()
  self.widgets.adsorbPop:setVisible(false)
end

function SceneEditorXyzView:IsAdsorb()
  return self.widgets.adsorbPop:isVisible()
end

function SceneEditorXyzView:RefreshAdsorb(curMode)
  self.widgets.popBtn:setIcon("ui://ugc_sceneeditor/mode4_" .. curMode)
  local cfg = {
    GetS(307066),
    GetS(307074),
    GetS(307075)
  }
  self.widgets.popBtn:setTitle(cfg[curMode] or "")
end

function SceneEditorXyzView:Visiable(flg)
  self.root:setVisible(flg)
end
