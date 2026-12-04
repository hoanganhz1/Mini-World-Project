local DataCenterWorkDetailCtrl = Class("DataCenterWorkDetailCtrl", ClassList.UIBaseCtrl)

function DataCenterWorkDetailCtrl:Create(param)
  return ClassList.DataCenterWorkDetailCtrl.new(param)
end

function DataCenterWorkDetailCtrl:Init(param)
  self.super:Init(param)
  if param then
    self.mapId = param.mapId
    self.mapState = param.mapState
  end
end

function DataCenterWorkDetailCtrl:Start()
  self.super:Start()
  self.view:InitView()
  if self.mapId and self.mapState then
    local param = {
      id = self.mapId
    }
    
    local function callback(data)
      if data then
        data.mapId = self.mapId
        data.mapState = self.mapState
        if GetInst("InspireDataService"):GetInspireIsOpen() then
          local function callback(pData)
            if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
              return
            end
            if tolua.isnull(self.view.root) then
              return
            end
            self.view:ShowAllData(data, pData)
          end
          
          local userData = {
            isPureInspire = true,
            mapId = data.mapId,
            staticType = 3
          }
          GetInst("InspireDataService"):GetInspireData(callback, userData)
        else
          self.view:ShowAllData(data)
        end
      end
    end
    
    GetInst("DataCenterService"):ReqWorkDetail(callback, param)
  end
end

function DataCenterWorkDetailCtrl:Refresh()
  self.super:Refresh()
  local exData = {
    cid = tostring(self.mapId)
  }
  standReportEvent("5", "MINI_CREATIONCENTER_DATA_3", "-", "view", exData)
end

function DataCenterWorkDetailCtrl:Reset()
  self.super:Reset()
end

function DataCenterWorkDetailCtrl:FGUIHandleEvent(eventName)
end

function DataCenterWorkDetailCtrl:M_btnReturnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("DataCenterWorkDetailAutoGen")
end

function DataCenterWorkDetailCtrl:M_btnEnterGameClick(obj, context)
end

function DataCenterWorkDetailCtrl:M_btnHelpClick(obj, context)
  local helpTip = self.view.widgets.frame_helpTip
  local helpBtn = self.view.widgets.m_btnHelp
  GRoot:getInstance():showPopup(helpTip, helpBtn, DOWN_PopupDirection)
  helpTip:SetFrameLevel(4)
  self.view.widgets.m_btnHelp:setTouchable(false)
end
