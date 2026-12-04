if not loadwwwcache then
  return
end
local class = loadwwwcache("class")
loadwwwcache("ui.base")
class.define("StoreMsgboxFrame", {
  OnInit = function(self)
    self:refresh({
      CenterBtn = {
        OnClick = function(this)
          print("CenterBtn OnClick")
          self:Destroy("ok")
        end
      },
      LeftBtn = {
        OnClick = function(this)
          print("LeftBtn OnClick")
          self:Destroy("cancel")
        end
      },
      RightBtn = {
        OnClick = function(this)
          print("RightBtn OnClick")
          self:Destroy("ok")
        end
      }
    })
    self:hook("StoreMsgboxFrameLeftBtn_OnClick();", "LeftBtn.OnClick")
    self:hook("StoreMsgboxFrameRightBtn_OnClick();", "RightBtn.OnClick")
    self:hook("StoreMsgboxFrameCenterBtn_OnClick();", "CenterBtn.OnClick")
    print("MessageBox UI OnInit ok")
  end,
  StoreMsgBox = function(self, type, note, title, titleId, costNum, needNum, replaceId)
    print("Hook StoreMsgBox , Using WaitClose", gDebugTraceback())
    StoreMsgBox(type, note, title, titleId, costNum, needNum, replaceId)
    return self:Open():WaitClose()
  end,
  Charge = function(self, cost)
    if AccountManager:getAccountData():isPaying() then
      ShowGameTips(GetS(534), 3)
    else
      local payId = tostring(GetPayCostId(cost))
      local miniDef = DefMgr:getMiniCoinDef(payId)
      if miniDef ~= nil then
        g_payMiniCoinNum = miniDef.Num
        ChargeMiniCoins(miniDef.Name, cost, payId)
      end
    end
  end
}, class.BaseUI)
class.define("MessageBoxFrame", {
  OnInit = function(self)
    self:refresh({
      CenterBtn = {
        OnClick = function(this)
          print("======== MessageBox CenterBtn OnClick =======")
          self:Destroy("center")
        end
      },
      LeftBtn = {
        OnClick = function(this)
          print("======== MessageBox LeftBtn OnClick =======")
          self:Destroy("left")
        end
      },
      RightBtn = {
        OnClick = function(this)
          print("======== MessageBox RightBtn OnClick =======")
          self:Destroy("right")
        end
      }
    })
    self:hook("MessageBoxFrameLeftBtn_OnClick();", "LeftBtn.OnClick")
    self:hook("MessageBoxFrameRightBtn_OnClick();", "RightBtn.OnClick")
    self:hook("MessageBoxFrameCenterBtn_OnClick();", "CenterBtn.OnClick")
  end,
  OnRefresh = function(self)
  end,
  OnDestroy = function(self)
    self:refresh({
      Desc = {
        text = {
          "",
          98,
          65,
          48
        }
      },
      Desc1 = {
        text = {
          "",
          98,
          65,
          48
        }
      }
    })
  end
}, class.BaseUI)
MiniLog("\229\138\160\232\189\189 messagebox from luascript/ui")
