gm_task_set = {}

function GM_task(player, taskids)
  MiniLog("call GM_Task", taskids)
  local tbids = {}
  if string.find(taskids, ",") then
    string.gsub(taskids, "[^,]+", function(w)
      table.insert(tbids, w)
    end)
  else
    table.insert(tbids, taskids)
  end
  if player then
    for index, value in pairs(tbids) do
      MiniLog(index, value)
      gm_task_set[tonumber(value)] = 1
    end
  end
end

local tyeren1 = {
  12522,
  817,
  12594,
  12502,
  11400,
  212
}

function GM_yeren1(player)
  for i = 1, table.getn(tyeren1) do
    ClientBackpack:addItem(tyeren1[i], 64)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tyeren1[i]).Name)
  end
  return
end

local tyeren2 = {
  801,
  828,
  1200,
  12599,
  1202,
  12003,
  12231,
  12232,
  12233,
  12234,
  11013,
  11003,
  11034,
  1203,
  1204,
  1205,
  12050,
  11023,
  11051
}

function GM_yeren2(player)
  for i = 1, table.getn(tyeren2) do
    ClientBackpack:addItem(tyeren2[i], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tyeren2[i]).Name)
  end
  return
end

local tyuancheng = {
  8,
  12221,
  12222,
  12223,
  12224,
  12280,
  12281,
  12282,
  12283,
  12284,
  12285,
  12540,
  12519,
  12050,
  12051
}

function GM_yuancheng(player)
  for i = 1, table.getn(tyuancheng) do
    ClientBackpack:addItem(tyuancheng[i], 999)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tyuancheng[i]).Name)
  end
  return
end

local tNew = {
  200,
  505,
  101,
  401,
  402,
  400,
  405,
  408
}

function GM_new(player)
  for i = 1, table.getn(tNew) do
    ClientBackpack:addItem(tNew[i], 128)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tNew[i]).Name)
  end
  return
end

local tYH = {
  12831,
  12832,
  12833,
  12834
}

function GM_yh(player)
  for i = 1, table.getn(tYH) do
    ClientBackpack:addItem(tYH[i], 64)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tYH[i]).Name)
  end
  return
end

local tYY = {
  691,
  692,
  693,
  694,
  690,
  695,
  696,
  697,
  698,
  699
}

function GM_yy(player)
  for i = 1, table.getn(tYY) do
    ClientBackpack:addItem(tYY[i], 64)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tYY[i]).Name)
  end
  return
end

local tWuQi = {
  12001,
  12002,
  12003,
  12004,
  12005,
  12050
}
local tZiDan = {
  12051,
  12052,
  12054
}

function GM_wuqi()
  for i = 1, table.getn(tWuQi) do
    ClientBackpack:addItem(tWuQi[i], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tWuQi[i]).Name)
  end
  for i = 1, table.getn(tZiDan) do
    ClientBackpack:addItem(tZiDan[i], 64)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tZiDan[i]).Name)
  end
end

function GM_0()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
end

local tYangMao = {
  600,
  601,
  602,
  603,
  604,
  605,
  606,
  607,
  608,
  609,
  610,
  611,
  612,
  613,
  614,
  615
}

function GM_ym()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, table.getn(tYangMao) do
    ClientBackpack:addItem(tYangMao[i], 128)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tYangMao[i]).Name)
  end
  return
end

local tTools = {
  11001,
  11002,
  11003,
  11004,
  11005,
  11011,
  11012,
  11013,
  11014,
  11015,
  11021,
  11022,
  11023,
  11024,
  11025,
  11031,
  11032,
  11033,
  11034,
  11035
}

function GM_gj()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, table.getn(tTools) do
    ClientBackpack:addItem(tTools[i], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTools[i]).Name)
  end
  return
end

local tHuJia = {
  12201,
  12202,
  12203,
  12204,
  12205,
  12211,
  12212,
  12213,
  12214,
  12215,
  12221,
  12222,
  12223,
  12224,
  12225,
  12231,
  12232,
  12233,
  12234,
  12235,
  12241,
  12242,
  12243,
  12244,
  12245
}

function GM_hj()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, table.getn(tHuJia) do
    ClientBackpack:addItem(tHuJia[i], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tHuJia[i]).Name)
  end
  return
end

local tRedStone = {
  701,
  703,
  705,
  707,
  709,
  710,
  711,
  712,
  715,
  716,
  717,
  718,
  720,
  724
}

function GM_hs()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, table.getn(tRedStone) do
    ClientBackpack:addItem(tRedStone[i], 64)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tRedStone[i]).Name)
  end
  ClientBackpack:addItem(706, 640)
  ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(706).Name)
  return
end

local tMachine = {
  725,
  728,
  729
}

function GM_jx()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  ClientBackpack:addItem(3800, 3)
  ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(3800).Name)
  for i = 1, table.getn(tMachine) do
    ClientBackpack:addItem(tMachine[i], 128)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tMachine[i]).Name)
  end
  return
end

local tTest1 = {
  1,
  1,
  2,
  3,
  4,
  5,
  6,
  7,
  8,
  9,
  100,
  101,
  102,
  104,
  105,
  106,
  107,
  108,
  109,
  112,
  113,
  114,
  115,
  122,
  123,
  126,
  200,
  201,
  202,
  203,
  204,
  205,
  206,
  207,
  208,
  209,
  210,
  211,
  212,
  213,
  214,
  215,
  216,
  217,
  218,
  219,
  220,
  221,
  222,
  223,
  224,
  225,
  226,
  227,
  228,
  229,
  230,
  231,
  236,
  237,
  238,
  239,
  240,
  241,
  242,
  243,
  300,
  301,
  302,
  303,
  304,
  305,
  306,
  307,
  308,
  309,
  310,
  311,
  312,
  313,
  400,
  401,
  402,
  403,
  404,
  405,
  406,
  408,
  409,
  410,
  411,
  412,
  413,
  414,
  415,
  416,
  417,
  500,
  501,
  502,
  503,
  504,
  505,
  506,
  507,
  509,
  510,
  511,
  513,
  514,
  515,
  516,
  517,
  518,
  519,
  520,
  521,
  522,
  523,
  524,
  525,
  526,
  527,
  529,
  530,
  531,
  534,
  535,
  540,
  541,
  547,
  548,
  549,
  600,
  601,
  602,
  603,
  604,
  605,
  606,
  607,
  608,
  609,
  610,
  611,
  612,
  613,
  614,
  615,
  616,
  617,
  618,
  619,
  620,
  621,
  622,
  623,
  624,
  625,
  626,
  627,
  628,
  629,
  630,
  631,
  632,
  633,
  634,
  635,
  636,
  637,
  638,
  639,
  640,
  641,
  642,
  643,
  644,
  645,
  646,
  647,
  648,
  649,
  650,
  651,
  652,
  653,
  654,
  655,
  656,
  657,
  658,
  659,
  660,
  661,
  662,
  663,
  664,
  665,
  666,
  667,
  668,
  669,
  670,
  671,
  672,
  673,
  674,
  675,
  676,
  677,
  678,
  679,
  680,
  681,
  682,
  700,
  701,
  702,
  703,
  704,
  705,
  706,
  707,
  708,
  709,
  710,
  711,
  712,
  715,
  716,
  717,
  718,
  719,
  720,
  724,
  725,
  726,
  728,
  729,
  730,
  731,
  800,
  801,
  802,
  803,
  804,
  805,
  806,
  807,
  808,
  809,
  810,
  811,
  812,
  813,
  814,
  815,
  816,
  817,
  819,
  820,
  822,
  823,
  824,
  828,
  829,
  830,
  832,
  833,
  834,
  839,
  11000,
  11001,
  11002,
  11003,
  11004,
  11005,
  11011,
  11012,
  11013,
  11014,
  11015,
  11021,
  11022,
  11023,
  11024,
  11025,
  11031,
  11032,
  11033,
  11034,
  11035,
  11041,
  11042,
  11043,
  11044,
  11045,
  11050,
  11051,
  11052,
  11055,
  11056,
  11200,
  11201,
  11202,
  11203,
  11204,
  11205,
  11207,
  11208,
  11209,
  11302,
  11303,
  11304,
  11306,
  11307,
  11308,
  11310,
  11314,
  11315,
  11316,
  11320,
  11321,
  11322,
  11323,
  11326,
  11400,
  11401,
  11402,
  11403,
  11500,
  11501,
  11502,
  11503,
  11504,
  11505,
  11506,
  11507,
  11508,
  11509,
  11510,
  11511,
  11512,
  11513,
  11514,
  11800,
  11804,
  11805,
  11806,
  11807,
  11809,
  11810,
  11811,
  11812,
  11813,
  11814,
  11815,
  11816,
  11817,
  11818,
  11819,
  11820,
  11821,
  11822,
  11900,
  11901,
  11902,
  11903,
  11904,
  11905,
  11906,
  11907,
  11908,
  11909,
  11910,
  11911,
  11912,
  11913,
  11914,
  11915,
  11916,
  11917,
  11918,
  11919,
  11920,
  11921,
  11922,
  11923,
  11924,
  11925,
  11926,
  11927,
  11928,
  11929,
  11935,
  11936,
  11937,
  11938,
  11939,
  12001,
  12002,
  12003,
  12004,
  12005,
  12050,
  12051,
  12052,
  12054,
  12201,
  12202,
  12203,
  12204,
  12205,
  12211,
  12212,
  12213,
  12214,
  12215,
  12221,
  12222,
  12223,
  12224,
  12225,
  12231,
  12232,
  12233,
  12234,
  12235,
  12241,
  12242,
  12243,
  12244,
  12245,
  12250,
  12251,
  12252,
  12500,
  12501,
  12502,
  12505,
  12506,
  12507,
  12508,
  12509,
  12510,
  12512,
  12513,
  12514,
  12515,
  12516,
  12517,
  12518,
  12519,
  12520,
  12521,
  12522,
  12523,
  12524,
  12525,
  12526,
  12527,
  12530,
  12531,
  12533,
  12700,
  12701,
  12702,
  12703,
  12704,
  12705,
  12706,
  12707,
  12708,
  12709,
  12710,
  12711,
  12712,
  12713,
  12714,
  12715,
  12716,
  12717,
  12718,
  12719,
  12720,
  12721,
  12722,
  12723,
  12724,
  12725,
  12726,
  12727,
  12728,
  12729,
  12730,
  12731,
  12732,
  12733,
  12734,
  12735,
  12736,
  12737,
  12738,
  12739,
  12740,
  12741,
  12742,
  12743,
  12744,
  12745,
  12746,
  12747,
  12748,
  12749,
  12750,
  12751,
  12752,
  12753,
  12754,
  12755,
  12756,
  12757,
  12758,
  12759,
  12760,
  12761,
  12762,
  12763,
  12764,
  12765,
  12766,
  12767,
  12768,
  12769,
  12770,
  12771,
  12772,
  12773,
  12774,
  12775,
  12776,
  12777,
  12778,
  12779,
  12780,
  12781,
  12782,
  12783,
  12784,
  12800,
  12801,
  12802,
  12803,
  12804,
  12805,
  12806,
  12807,
  12808,
  12809,
  12810,
  12811,
  12812,
  12813,
  12814,
  12815,
  12816,
  12817,
  12818,
  12819,
  12820,
  12821,
  12822,
  12823,
  12824,
  12825,
  12826,
  12827,
  12828,
  12829,
  12830,
  12831,
  12832,
  12833,
  12834,
  12835,
  12836,
  12837,
  12838,
  12839,
  12840,
  12841,
  12842,
  12843,
  12844,
  12845,
  12846,
  12847,
  12848,
  12849,
  12850,
  12851,
  12852,
  12853,
  12854,
  12855,
  12856,
  12857,
  12858,
  12859,
  12860,
  12861,
  12862,
  12863,
  12864,
  12865,
  12866,
  12867,
  12868,
  12869,
  12900,
  13001,
  13002,
  13003,
  13004,
  13005,
  13006,
  13007,
  13008,
  13101,
  13102,
  13105,
  13107,
  13108,
  13109,
  13117,
  13400,
  13401,
  13402,
  13403,
  13404,
  13407,
  13408,
  13501,
  13502,
  13800,
  13802,
  13804,
  13807
}

function GM_1()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 0
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_2()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 30
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_3()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 60
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_4()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 90
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_5()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 120
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_6()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 150
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_7()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 180
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_8()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 210
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_9()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 240
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_10()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 270
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_11()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 300
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_12()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 330
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_13()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 360
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_14()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 390
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_15()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 420
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_16()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 450
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_17()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 480
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_18()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 510
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_19()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 540
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_20()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 570
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_21()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 600
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_22()
  ClientBackpack:clearPack()
  ClientCurGame:sendChat("\230\184\133\233\153\164\232\131\140\229\140\133")
  for i = 1, 30 do
    local k = 630
    ClientBackpack:addItem(tTest1[i + k], 1)
    ClientCurGame:sendChat("\232\142\183\229\190\151" .. DefMgr:getItemDef(tTest1[i + k]).Name)
  end
  return
end

function GM_mybuff()
  MainPlayerAttrib:addBuff(1, 2)
end

function GM_clearbuff()
  MainPlayerAttrib:removeBuff(1)
end

function GM_showhand()
  print("GM_showhand:")
  if CurMainPlayer then
    print("111:")
    CurMainPlayer:setShowHandState(true)
  end
end

function GM_officialai()
  GetInst("AIProjectManager"):GenerateOfficialAI()
end
