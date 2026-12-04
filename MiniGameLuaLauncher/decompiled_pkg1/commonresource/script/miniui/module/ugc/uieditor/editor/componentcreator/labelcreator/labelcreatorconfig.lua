local LabelCreatorConfig = {}

local function hex2rgb(hex)
  if not hex or type(hex) ~= "string" or #hex ~= 7 then
    return
  end
  hex = hex:gsub("#", "")
  return {
    r = tonumber("0x" .. hex:sub(1, 2)),
    g = tonumber("0x" .. hex:sub(3, 4)),
    b = tonumber("0x" .. hex:sub(5, 6))
  }
end

LabelCreatorConfig.firstType = {defualt = "defualt"}
LabelCreatorConfig.secondType = {
  TextGroup = "TextGroup",
  LineGroup = "LineGroup",
  TitleGroup = "TitleGroup",
  NormalGroup = "NormalGroup"
}
LabelCreatorConfig.TextAlign = {
  horizontalLeft = DEVUI_TEXT_HORIZONTAL_ALIGN_LEFT,
  horizontalCenter = DEVUI_TEXT_HORIZONTAL_ALIGN_CENTER,
  horizontalRight = DEVUI_TEXT_HORIZONTAL_ALIGN_RIGHT,
  verticalTop = DEVUI_TEXT_VERTICAL_ALIGN_TOP,
  verticalCenter = DEVUI_TEXT_VERTICAL_ALIGN_CENTER,
  verticalButtom = DEVUI_TEXT_VERTICAL_ALIGN_BUTTOM
}
LabelCreatorConfig.LabelConfigs = {
  {
    firstType = LabelCreatorConfig.firstType.defualt,
    title = GetS(305058),
    iconNormal = "label_defualt_1",
    iconSelect = "label_defualt_2",
    groups = {
      {
        secondType = LabelCreatorConfig.secondType.TextGroup,
        title = GetS(305058)
      },
      {
        secondType = LabelCreatorConfig.secondType.TitleGroup,
        itemArray = {
          {
            url = not isAbroadEvn() and "http://ws-mdownload.mini1.cn/party/20230612103401.png" or "https://hwimage-cdn.mini1.cn/a/20231026/41d9b4d95f3227caaedbf2f254b0b893.png",
            name = GetS(305059),
            title = GetS(305059),
            titleColor = hex2rgb("#FFFFFF"),
            titleSize = 40,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#171717"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 180,
            height = 80
          },
          {
            url = not isAbroadEvn() and "http://ws-mdownload.mini1.cn/party/20230612103408.png" or "https://hwimage-cdn.mini1.cn/a/20231026/ad327a0dd17651073df7349a3d87d0ef.png",
            name = GetS(305060),
            title = GetS(305060),
            titleColor = hex2rgb("#FFFFFF"),
            titleSize = 32,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 180,
            height = 80
          },
          {
            url = not isAbroadEvn() and "http://ws-mdownload.mini1.cn/party/20230612103414.png" or "https://hwimage-cdn.mini1.cn/a/20231026/c95fbaaa3052f0026335c32ab7c3f3fe.png",
            name = GetS(305061),
            title = GetS(305061),
            titleColor = hex2rgb("#FFFFFF"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 180,
            height = 80
          }
        }
      },
      {
        secondType = LabelCreatorConfig.secondType.LineGroup
      },
      {
        secondType = LabelCreatorConfig.secondType.TextGroup,
        title = GetS(305057)
      },
      {
        secondType = LabelCreatorConfig.secondType.NormalGroup,
        itemArray = {
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113711.png",
            name = GetS(305062) .. "1",
            title = GetS(305063),
            titleColor = hex2rgb("#F4D538"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113721.png",
            name = GetS(305062) .. "2",
            title = GetS(305063),
            titleColor = hex2rgb("#994B28"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113727.png",
            name = GetS(305062) .. "3",
            title = GetS(305063),
            titleColor = hex2rgb("#EF2D2D"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113743.png",
            name = GetS(305062) .. "4",
            title = GetS(305063),
            titleColor = hex2rgb("#0AAA1A"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113800.png",
            name = GetS(305062) .. "5",
            title = GetS(305063),
            titleColor = hex2rgb("#0084FA"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          }
        }
      },
      {
        secondType = LabelCreatorConfig.secondType.NormalGroup,
        itemArray = {
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113811.png",
            name = GetS(305062) .. "6",
            title = GetS(305063),
            titleColor = hex2rgb("#F4D538"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = true,
            outlineColor = hex2rgb("#000000"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113821.png",
            name = GetS(305062) .. "7",
            title = GetS(305063),
            titleColor = hex2rgb("#FFFFFF"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = true,
            outlineColor = hex2rgb("#D49142"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113831.png",
            name = GetS(305062) .. "8",
            title = GetS(305063),
            titleColor = hex2rgb("#FEFFFF"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = true,
            outlineColor = hex2rgb("#EF2D2D"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#EF2D2D"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113839.png",
            name = GetS(305062) .. "9",
            title = GetS(305063),
            titleColor = hex2rgb("#7CDA70"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = true,
            outlineColor = hex2rgb("#000000"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          },
          {
            url = "http://ws-mdownload.mini1.cn/party/20230612113851.png",
            name = GetS(305062) .. "10 ",
            title = GetS(305063),
            titleColor = hex2rgb("#00B7F1"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = true,
            outlineColor = hex2rgb("#0084FA"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 120,
            height = 42
          }
        }
      }
    }
  }
}
LabelCreatorConfig.InputConfigs = {
  {
    firstType = LabelCreatorConfig.firstType.defualt,
    title = GetS(305058),
    iconNormal = "label_defualt_1",
    iconSelect = "label_defualt_2",
    groups = {
      {
        secondType = LabelCreatorConfig.secondType.TextGroup,
        title = GetS(305058)
      },
      {
        secondType = LabelCreatorConfig.secondType.TitleGroup,
        itemArray = {
          {
            url = not isAbroadEvn() and "http://ws-mdownload.mini1.cn/party/20230612115222.png" or "https://hwimage-cdn.mini1.cn/a/20231026/c95fbaaa3052f0026335c32ab7c3f3fe.png",
            name = GetS(100970),
            title = GetS(100970),
            titleColor = hex2rgb("#FFFFFF"),
            titleSize = 26,
            titleHorizontal = LabelCreatorConfig.TextAlign.horizontalCenter,
            titleVertical = LabelCreatorConfig.TextAlign.verticalCenter,
            outlineEnable = false,
            outlineColor = hex2rgb("#FFFF00"),
            outlineSize = 1,
            shadowEnable = false,
            shadowColor = hex2rgb("#FFFFFF"),
            angle = 45,
            distance = 4,
            alpha = 100,
            width = 180,
            height = 80
          }
        }
      }
    }
  }
}
_G.LabelCreatorConfig = LabelCreatorConfig
