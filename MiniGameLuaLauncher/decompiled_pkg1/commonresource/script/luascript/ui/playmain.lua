if not loadwwwcache then
  return
end
local class = loadwwwcache("class")
loadwwwcache("ui.base")
local itween = loadwwwcache("itween")
class.define("PlayMainFrame", {
  OnInit = function(self)
    print(" ========= add PlayMainFrame ========= ")
  end,
  OnLoad = function(self)
    print("PlayMainFrame OnLoad")
  end,
  OnShow = function(self)
    print("PlayMainFrame OnShow")
  end,
  OnHide = function(self)
    print("PlayMainFrame OnHide")
  end,
  OnEvent = function(self)
    print("PlayMainFrame OnEvent")
  end,
  OnUpdate = function(self)
    print("PlayMainFrame OnUpdate")
  end,
  OnRefresh = function(self)
    print("PlayMainFrame OnRefresh")
  end,
  OnLoop = function(self)
    print("PlayMainFrame OnLoop")
  end
}, class.BaseUI)
class.define("GongNengFrame", {
  OnInit = function(self)
    print(" ========= add GongNengFrame ========= ")
    self:hook("GongNengFrame_OnShow();", "OnShow")
  end,
  OnLoad = function(self)
    print("GongNengFrame OnLoad")
  end,
  OnShow = function(self)
    print("GongNengFrame OnShow")
    self:Refresh()
  end,
  OnHide = function(self)
    print("GongNengFrame OnHide")
  end,
  OnEvent = function(self)
    print("GongNengFrame OnEvent")
  end,
  OnUpdate = function(self)
    print("GongNengFrame OnUpdate")
  end,
  OnRefresh = function(self)
    print("GongNengFrame OnRefresh")
    self:refresh({
      MenuArrow = {visible = false},
      ScreenshotBtn = {visible = false}
    }, true)
  end,
  OnLoop = function(self)
    print("GongNengFrame OnLoop")
  end
}, class.BaseUI)
class.define("SetMenuFrame", {
  OnInit = function(self)
    print(" ========= add SetMenuFrame ========= ")
    self:refresh({
      MainMenuBtn = {
        OnClick = function()
          print("\231\130\185\229\135\187\232\191\148\229\155\158\228\184\187\232\143\156\229\141\149")
          self.cluster.world.leave()
        end
      }
    })
    self:hook("SetMenuFrame_OnShow();", "OnShow")
    self:hook("MainMenuBtn_OnClick();", "MainMenuBtn.OnClick")
  end,
  OnLoad = function(self)
    print("SetMenuFrame OnLoad")
  end,
  OnShow = function(self)
    print("SetMenuFrame OnShow")
    SetMenuFrame_OnShow()
    self:Refresh()
  end,
  OnHide = function(self)
    print("SetMenuFrame OnHide")
  end,
  OnEvent = function(self)
    print("SetMenuFrame OnEvent")
  end,
  OnUpdate = function(self)
    print("SetMenuFrame OnUpdate")
  end,
  OnRefresh = function(self)
    print("SetMenuFrame OnRefresh")
  end,
  OnLoop = function(self)
    print("SetMenuFrame OnLoop")
  end
}, class.BaseUI)
class.define("NewStoreFrame", {
  OnInit = function(self)
    print(" ========= add NewStoreFrame ========= ")
    self:hook("NewStoreFrame_OnShow();", "OnShow")
  end,
  OnLoad = function(self)
    print("NewStoreFrame OnLoad")
  end,
  OnShow = function(self)
    print("NewStoreFrame OnShow")
    NewStoreFrame_OnShow()
    self:Refresh()
  end,
  OnHide = function(self)
    print("NewStoreFrame OnHide")
  end,
  OnEvent = function(self)
    print("NewStoreFrame OnEvent")
  end,
  OnUpdate = function(self)
    print("NewStoreFrame OnUpdate")
  end,
  OnRefresh = function(self)
    print("NewStoreFrame OnRefresh")
    self:refresh({
      LeftFrame = {
        Btn6 = {visible = false}
      },
      Top = {
        MyMiniBean = {
          AddIcon = {visible = false}
        },
        MyMiniCoin = {
          AddIcon = {visible = false}
        }
      }
    }, true)
  end,
  OnLoop = function(self)
    print("NewStoreFrame OnLoop")
  end
}, class.BaseUI)
