local ShopUIRequire = Class("ShopUIRequire")

function ShopUIRequire:Init()
end

function ShopUIRequire:GetStartUpRequires()
  return nil
end

function ShopUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/DiscountMall/DiscountMallDataManager.lua",
    "miniui/module/DiscountMall/DiscountMallInterface.lua",
    "miniui/module/SkinShopRecommend/SkinShopRecommendConfig.lua",
    "miniui/module/shop/main_weapon/GunSkin.lua",
    "miniui/module/shopGashapon/GashponManger.lua",
    "miniui/module/shop/shopYinXiangCard/YinxiangCardManager.lua",
    "miniui/module/shop/skinDiscount/SkinDiscountManager.lua",
    "miniui/module/CustomAvatar/CustomAvatarCtrl.lua",
    "miniui/module/CustomAvatar/CustomAvatarModel.lua",
    "miniui/module/CustomAvatar/CustomAvatarView.lua",
    "miniui/module/CustomAvatar/CustomAvatarAutoGen.lua"
  }
  return list
end

function ShopUIRequire:GetEnterLobbyRequires()
  return nil
end

function ShopUIRequire:GetMapLoadingRequires()
  return nil
end

function ShopUIRequire:GetUIModuleRequires()
  local list = {
    MisraDiscountMall = "miniui/module/DiscountMall/misra",
    shopMountsSelect = "miniui/module/shopMountsSelect",
    shopMountsProgressTips = "miniui/module/shopMountsProgressTips",
    weaponSkinDetail = "miniui/module/weaponSkinDetail",
    main_weapon = "miniui/module/shop/main_weapon",
    zhongzhongyiji = "miniui/module/killEffect/zhongzhongyiji",
    ShopKillEffect = "miniui/module/killEffect/ShopKillEffect",
    weaponGain = "miniui/module/weaponGain",
    weaponUseDesc = "miniui/module/weaponUseDesc",
    OrderSwitch = "miniui/module/OrderSwitch",
    VipContent = "miniui/module/VipContent",
    VipContent2 = "miniui/module/VipContent2",
    VipPayment = "miniui/module/VipPayment",
    ShareChannel = "miniui/module/ShareChannel",
    shopMountsConvert = "miniui/module/shopMounts/shopMountsConvert",
    shopMountsWarehouse = "miniui/module/shopMounts/shopMountsWarehouse",
    flow = "miniui/module/flow",
    gashaponCheap = "miniui/module/shopGashapon/gashaponCheap",
    MiniUIShopCommend = "miniui/module/MiniUIShopCommend",
    Comp_rewards = "miniui/module/shopGashapon/Comp_rewards",
    Exchange_Shop = "miniui/module/shopGashapon/Exchange_Shop",
    Reward_Preview = "miniui/module/shopGashapon/Reward_Preview",
    BubbleSell = "miniui/module/shop/bubbleSell",
    VipEntrySell = "miniui/module/shop/VipEntrySell",
    main_yinxiangCard = "miniui/module/shop/shopYinXiangCard/main_yinxiangCard",
    mian_cardActivate = "miniui/module/shop/shopYinXiangCard/mian_cardActivate",
    main_Recharge = "miniui/module/main_Recharge",
    BuySkinMsgBox = "miniui/module/shop/skinDiscount/BuySkinMsgBox",
    SkinDiscountTips = "miniui/module/shop/skinDiscount/SkinDiscountTips",
    ShopCustomSkinLibv2 = "miniui/module/ShopCustomSkinLibv2",
    CustomAvatar = "miniui/module/CustomAvatar"
  }
  return list
end

function ShopUIRequire:GetUIModuleExtraRequires()
  local list = {
    SkinShopRecommendCtrl = {
      "miniui/module/SkinShopRecommend/SkinShopRecommendModel.lua",
      "miniui/module/SkinShopRecommend/SkinShopRecommendView.lua",
      "miniui/module/SkinShopRecommend/SkinShopRecommendCtrl.lua"
    }
  }
  return list
end
