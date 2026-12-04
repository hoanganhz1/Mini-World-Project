local SettingItemQuickBtn = ClassEx("SettingItemQuickBtn", ClassList.SettingItemBase)

function SettingItemQuickBtn:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  end
  self:Refresh()
end

function SettingItemQuickBtn:InitView()
  if self.root and self.config then
    self.widgets = {}
    self.widgets.list = self.root:getChild("list")
    if self.widgets.list and self.config and self.config.list then
      self.widgets.list:removeChildren()
      for i = 1, #self.config.list do
        local item = self.widgets.list:addItemFromPool()
        if item then
          local cfg = self.config.list[i]
          local icon = cfg.icon
          if icon then
            item:setIcon(icon)
          end
          local text = cfg.text
          if text then
            item:setTitle(text)
          end
          FuiRegisterEvent(item, UIEventType_Click, cc.handler(self, function(this)
            if cfg.gotoFlg == "trigger" then
              local param = {
                fromId = 1,
                actorType = VisualCodeDef.ActorType.Global,
                callback = function()
                end
              }
              GetInst("VisualCodeInterface"):OpenVisualCode(param)
              GetInst("VisualCodeInterface"):SetOperateObjParam({type = "Global", id = 0})
              GetInst("UGCCommon"):SendTeachingCourseMsg(24001)
              GetInst("UGCCommon"):UGCStandReportEvent("5013", "MINI_ADVANCEDMODEDEVELOP_PLAYMETHOD", "Trigger", "click")
            elseif cfg.gotoFlg == "script" then
              GetInst("MiniUIManager"):AddPackage({
                "miniui/miniworld/commonTexture"
              })
              GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
              GetInst("UGCCommon"):UGCStandReportEvent("5013", "MINI_ADVANCEDMODEDEVELOP_PLAYMETHOD", "Script", "click")
            elseif cfg.gotoFlg == "uiEditor" then
              if GetInst("SceneEditorMsgHandler") then
                GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool, {
                  lib = 1,
                  pageIndex = 1,
                  firstClassifyID = 5
                })
              end
              GetInst("VisualCodeInterface"):SetOperateObjParam({type = "UI", id = 0})
              GetInst("UGCCommon"):UGCStandReportEvent("5013", "MINI_ADVANCEDMODEDEVELOP_PLAYMETHOD", "UIEditor", "click")
            elseif cfg.gotoFlg == "shop" then
              GongNengFrameDeveloperStoreBtn_OnClick()
              GetInst("UGCCommon"):UGCStandReportEvent("5013", "MINI_ADVANCEDMODEMORE_DEVELOPERSTORE", "-", "click")
            end
          end), 101)
        end
      end
    end
  end
end

function SettingItemQuickBtn:Refresh()
end
