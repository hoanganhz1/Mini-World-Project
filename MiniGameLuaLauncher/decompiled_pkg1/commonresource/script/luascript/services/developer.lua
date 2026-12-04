if not class then
  return
end
loadwwwcache("accountcs")
cpp_const.ITEM_ID_MINI_COIN = cpp_const.ITEM_ID_MINI_COIN or 10002
class.define("BaseMapObjectAtClient", {
  const = {
    get = function(self)
      return cpp_const
    end
  },
  cluster = {
    get = function(self)
      return self.service.cluster
    end
  },
  info = {
    get = function(self)
      local data = self.data
      if data then
        return {
          Version = data.Version,
          MapID = data.MapID,
          Uin = data.Uin,
          cls = self.__cls__
        }
      else
        return {}
      end
    end
  },
  remote_call = function(self, methodname, ...)
    local methods = self.methods
    if not methods[methodname] then
      print("\228\184\141\229\144\136\230\179\149\231\154\132\229\135\189\230\149\176 methodname = ", methodname)
      return ErrorCode.FAILED
    end
    local cltinfo = self.info
    local account = AccountManager.account
    local Uin = account.Uin
    cltinfo.Caller = {Uin = Uin}
    self.cltinfo = cltinfo
    do
      local precheck = self.pre and self.pre[methodname]
      if type(precheck) == "function" then
        local code, msg = precheck(self, ...)
        if code ~= ErrorCode.OK then
          print("\229\137\141\231\189\174\230\163\128\230\159\165\229\135\186\233\148\153 ", ErrorCode[code], " msg:", msg, " methodname ", methodname, "\229\143\130\230\149\176:", ...)
          return code
        end
      end
    end
    local ret = {
      self.cluster.shopsvr.dev_call(cltinfo, methodname, ...)
    }
    print("developer remove call ", {
      cltinfo,
      methodname,
      ...
    }, "=>", ret)
    self.cltinfo = nil
    if ret[2] then
      local tosync = table.remove(ret, 2)
      self:sync(tosync)
    end
    if ret[1] ~= ErrorCode.OK then
      return ret[1]
    end
    local f = self[methodname]
    local a = {
      ...
    }
    for i = 2, #ret do
      table.insert(a, ret[i])
    end
    return f(self, unpack(a))
  end
})
class.define("MapStore", {
  devconfig = {
    get = function(self)
      if utils.env < 10 then
        return loadwwwcache("res.Developer")
      else
        return loadwwwcache("res.Developer_HW")
      end
    end
  }
}, class.MapStoreForServerAndClient, class.BaseMapObjectAtClient)
class.define("MapBag", {}, class.MapBagForServerAndClient, class.BaseMapObjectAtClient)
class.define("Developer", {
  cfg = {
    get = function(self)
      local DevConfig = delegate(function()
        if utils.env < 10 then
          return loadwwwcache("res.Developer")
        else
          return loadwwwcache("res.Developer_HW")
        end
      end)
      local data = self.data
      return DevConfig and DevConfig.Developer and DevConfig.Developer[data.Level]
    end
  }
}, class.DeveloperForServerAndClient, class.BaseMapObjectAtClient)
local developer_whitelist = {
  [1000] = true,
  [1001] = true,
  [1005] = true,
  [1117] = true,
  [1118] = true,
  [1123] = true,
  [2000] = true,
  [2222] = true,
  [160669] = true,
  [226258] = true,
  [304843] = true,
  [367190] = true,
  [622711] = true,
  [1078551] = true,
  [1154525] = true,
  [1855309] = true,
  [2576116] = true,
  [2889310] = true,
  [3014881] = true,
  [3229266] = true,
  [3639521] = true,
  [5033389] = true,
  [5269274] = true,
  [5564296] = true,
  [5718918] = true,
  [5868069] = true,
  [6581014] = true,
  [7807224] = true,
  [8843990] = true,
  [9464856] = true,
  [9578691] = true,
  [10973758] = true,
  [12763744] = true,
  [13466512] = true,
  [14694518] = true,
  [15477421] = true,
  [15491457] = true,
  [17924118] = true,
  [18613295] = true,
  [18778043] = true,
  [18824965] = true,
  [18970656] = true,
  [19641155] = true,
  [19939017] = true,
  [20248589] = true,
  [20366948] = true,
  [20383340] = true,
  [20422572] = true,
  [20549154] = true,
  [20933993] = true,
  [21651131] = true,
  [21996374] = true,
  [22814300] = true,
  [22981163] = true,
  [23587237] = true,
  [23863561] = true,
  [23894652] = true,
  [24133113] = true,
  [24716139] = true,
  [25057594] = true,
  [26775621] = true,
  [27994620] = true,
  [28163404] = true,
  [28244399] = true,
  [28850696] = true,
  [29157508] = true,
  [29568648] = true,
  [29616681] = true,
  [29981011] = true,
  [30402641] = true,
  [30424864] = true,
  [31035469] = true,
  [31740690] = true,
  [32350026] = true,
  [32596640] = true,
  [33571884] = true,
  [34510118] = true,
  [35322237] = true,
  [35398374] = true,
  [35938054] = true,
  [37271291] = true,
  [37383551] = true,
  [39102218] = true,
  [39482895] = true,
  [40553920] = true,
  [40619945] = true,
  [40771042] = true,
  [40870724] = true,
  [41380245] = true,
  [41521829] = true,
  [41586156] = true,
  [41754616] = true,
  [41757504] = true,
  [41768008] = true,
  [42059476] = true,
  [42114197] = true,
  [42344129] = true,
  [42602917] = true,
  [42705764] = true,
  [43358727] = true,
  [44050458] = true,
  [44832192] = true,
  [45489302] = true,
  [45716054] = true,
  [47437950] = true,
  [47713237] = true,
  [48192232] = true,
  [48822484] = true,
  [48974878] = true,
  [49449745] = true,
  [49605286] = true,
  [50040658] = true,
  [51321692] = true,
  [51976037] = true,
  [52403850] = true,
  [52994064] = true,
  [54473067] = true,
  [54699054] = true,
  [55413995] = true,
  [55449103] = true,
  [55612717] = true,
  [55629313] = true,
  [55817432] = true,
  [56040411] = true,
  [56157721] = true,
  [56160198] = true,
  [57232893] = true,
  [57558305] = true,
  [57763421] = true,
  [57784194] = true,
  [57883487] = true,
  [57916222] = true,
  [58137947] = true,
  [58536107] = true,
  [58654483] = true,
  [58817205] = true,
  [58837652] = true,
  [59722992] = true,
  [60899705] = true,
  [60914470] = true,
  [61086333] = true,
  [61866339] = true,
  [62639113] = true,
  [63130941] = true,
  [63345214] = true,
  [63412239] = true,
  [63785042] = true,
  [64915640] = true,
  [65466266] = true,
  [65910835] = true,
  [65978675] = true,
  [66173425] = true,
  [66225372] = true,
  [66566841] = true,
  [66732537] = true,
  [66948636] = true,
  [67053402] = true,
  [67712689] = true,
  [68894374] = true,
  [69234596] = true,
  [69700945] = true,
  [70443711] = true,
  [71009972] = true,
  [71371452] = true,
  [72458055] = true,
  [72724020] = true,
  [72884752] = true,
  [73251584] = true,
  [73497765] = true,
  [74654702] = true,
  [74721289] = true,
  [75868704] = true,
  [76040836] = true,
  [77999641] = true,
  [78060047] = true,
  [78740664] = true,
  [78854423] = true,
  [79172494] = true,
  [79681417] = true,
  [79799264] = true,
  [79924112] = true,
  [80542816] = true,
  [81666594] = true,
  [82234079] = true,
  [82636503] = true,
  [82719187] = true,
  [82740213] = true,
  [83170749] = true,
  [83873221] = true,
  [83988231] = true,
  [84456297] = true,
  [84497923] = true,
  [84983536] = true,
  [85522489] = true,
  [85596893] = true,
  [86554733] = true,
  [87282987] = true,
  [87641376] = true,
  [88136755] = true,
  [88239913] = true,
  [88510475] = true,
  [89112784] = true,
  [89424809] = true,
  [90502705] = true,
  [90649209] = true,
  [90686355] = true,
  [91114401] = true,
  [91833506] = true,
  [92375007] = true,
  [92876288] = true,
  [93395846] = true,
  [93563615] = true,
  [93597553] = true,
  [94386963] = true,
  [96068228] = true,
  [96285717] = true,
  [96697691] = true,
  [97153088] = true,
  [97571830] = true,
  [97756061] = true,
  [98226400] = true,
  [98648576] = true,
  [98871089] = true,
  [98913523] = true,
  [99347115] = true,
  [100891236] = true,
  [101863836] = true,
  [104255160] = true,
  [104694802] = true,
  [105934463] = true,
  [106458375] = true,
  [106717671] = true,
  [107795150] = true,
  [108665501] = true,
  [109904594] = true,
  [111734955] = true,
  [112687422] = true,
  [112978022] = true,
  [113216004] = true,
  [113610014] = true,
  [113864701] = true,
  [113890924] = true,
  [114671017] = true,
  [115137593] = true,
  [115485392] = true,
  [115510287] = true,
  [115829348] = true,
  [116059913] = true,
  [116136873] = true,
  [116856125] = true,
  [118003774] = true,
  [119000639] = true,
  [119114981] = true,
  [119457934] = true,
  [120043351] = true,
  [120274604] = true,
  [120566548] = true,
  [120704254] = true,
  [120914221] = true,
  [122037907] = true,
  [122111687] = true,
  [122120459] = true,
  [123016240] = true,
  [123339931] = true,
  [123456786] = true,
  [123890826] = true,
  [124398822] = true,
  [124757488] = true,
  [125493798] = true,
  [125572535] = true,
  [128122424] = true,
  [129178915] = true,
  [129404233] = true,
  [129780427] = true,
  [130036530] = true,
  [130304324] = true,
  [130811646] = true,
  [132015233] = true,
  [134409482] = true,
  [134802622] = true,
  [135754567] = true,
  [136682878] = true,
  [137244837] = true,
  [137495379] = true,
  [137507804] = true,
  [137757029] = true,
  [138214487] = true,
  [138455501] = true,
  [138622670] = true,
  [138890368] = true,
  [139072032] = true,
  [139246171] = true,
  [139705252] = true,
  [140513815] = true,
  [140759344] = true,
  [141001872] = true,
  [141223813] = true,
  [144433928] = true,
  [145722100] = true,
  [146405509] = true,
  [146474607] = true,
  [147128814] = true,
  [147133634] = true,
  [147149402] = true,
  [147275701] = true,
  [149182385] = true,
  [149314886] = true,
  [149931945] = true,
  [151107344] = true,
  [152781562] = true,
  [154782962] = true,
  [155099428] = true,
  [155444177] = true,
  [155678371] = true,
  [160011446] = true,
  [160511361] = true,
  [160818440] = true,
  [161060624] = true,
  [161118436] = true,
  [162158918] = true,
  [162526383] = true,
  [163388380] = true,
  [166946454] = true,
  [168590794] = true,
  [169036981] = true,
  [169792697] = true,
  [172496513] = true,
  [172795241] = true,
  [173089283] = true,
  [173731383] = true,
  [174493726] = true,
  [176172907] = true,
  [176422580] = true,
  [176964465] = true,
  [177731333] = true,
  [179122234] = true,
  [179214493] = true,
  [180083420] = true,
  [180530078] = true,
  [180693499] = true,
  [180719744] = true,
  [183665023] = true,
  [183757227] = true,
  [185984349] = true,
  [186545219] = true,
  [187429694] = true,
  [187587800] = true,
  [188153006] = true,
  [189009450] = true,
  [189953391] = true,
  [192887457] = true,
  [193159380] = true,
  [193343480] = true,
  [193866135] = true,
  [193884145] = true,
  [194513393] = true,
  [195274675] = true,
  [195306561] = true,
  [195959692] = true,
  [196167906] = true,
  [196185704] = true,
  [198158240] = true,
  [198374065] = true,
  [198840638] = true,
  [198980860] = true,
  [199041455] = true,
  [199886106] = true,
  [199923759] = true,
  [202286816] = true,
  [202734803] = true,
  [203000630] = true,
  [207612011] = true,
  [209625502] = true,
  [211126727] = true,
  [213347530] = true,
  [213418552] = true,
  [213494827] = true,
  [213979477] = true,
  [214090550] = true,
  [216144393] = true,
  [216236086] = true,
  [216959548] = true,
  [217800462] = true,
  [218108762] = true,
  [219230974] = true,
  [219562142] = true,
  [219575622] = true,
  [219778079] = true,
  [219896756] = true,
  [221474132] = true,
  [222041831] = true,
  [222145631] = true,
  [222165932] = true,
  [222199044] = true,
  [222820406] = true,
  [223460414] = true,
  [223810260] = true,
  [223830089] = true,
  [223839720] = true,
  [224917856] = true,
  [226172186] = true,
  [228081981] = true,
  [228970392] = true,
  [229492842] = true,
  [229498132] = true,
  [229768501] = true,
  [230626342] = true,
  [233542588] = true,
  [234184734] = true,
  [235633586] = true,
  [235801876] = true,
  [235857381] = true,
  [237737093] = true,
  [240189592] = true,
  [240470104] = true,
  [241454966] = true,
  [242039329] = true,
  [242367535] = true,
  [243191419] = true,
  [243575024] = true,
  [246469097] = true,
  [247312290] = true,
  [247361079] = true,
  [247466722] = true,
  [250826397] = true,
  [251026918] = true,
  [253193602] = true,
  [254420973] = true,
  [255130456] = true,
  [255219259] = true,
  [255285771] = true,
  [257093154] = true,
  [258831016] = true,
  [259092562] = true,
  [259505398] = true,
  [259850719] = true,
  [260235586] = true,
  [260918954] = true,
  [261638259] = true,
  [261682370] = true,
  [261845814] = true,
  [266391441] = true,
  [266608376] = true,
  [268489997] = true,
  [268706099] = true,
  [271230995] = true,
  [271830299] = true,
  [272049110] = true,
  [273254966] = true,
  [274286740] = true,
  [274496134] = true,
  [275854064] = true,
  [276869238] = true,
  [277043652] = true,
  [278185014] = true,
  [279067834] = true,
  [279571643] = true,
  [279597761] = true,
  [282376401] = true,
  [282452319] = true,
  [284545936] = true,
  [284859867] = true,
  [287179504] = true,
  [293807670] = true,
  [294179322] = true,
  [295376402] = true,
  [296205067] = true,
  [297523156] = true,
  [298036301] = true,
  [299026865] = true,
  [299523398] = true,
  [301684741] = true,
  [302015213] = true,
  [302898465] = true,
  [304591399] = true,
  [307834875] = true,
  [308463324] = true,
  [308809295] = true,
  [308836469] = true,
  [313486495] = true,
  [314053056] = true,
  [314953380] = true,
  [316180660] = true,
  [317129766] = true,
  [317360328] = true,
  [318483497] = true,
  [318586933] = true,
  [320458273] = true,
  [322748555] = true,
  [322792062] = true,
  [324559063] = true,
  [326025695] = true,
  [327465647] = true,
  [328540644] = true,
  [333778370] = true,
  [333826829] = true,
  [334559060] = true,
  [335601817] = true,
  [335689379] = true,
  [336440490] = true,
  [339332387] = true,
  [339769748] = true,
  [341200806] = true,
  [343011226] = true,
  [343396825] = true,
  [343841508] = true,
  [348639222] = true,
  [349103882] = true,
  [349677346] = true,
  [351076894] = true,
  [355081261] = true,
  [355196595] = true,
  [355472368] = true,
  [356511246] = true,
  [356624790] = true,
  [356768494] = true,
  [357027410] = true,
  [357719211] = true,
  [358323195] = true,
  [359265253] = true,
  [360811670] = true,
  [361481196] = true,
  [361955615] = true,
  [362932135] = true,
  [364951383] = true,
  [364971319] = true,
  [366109162] = true,
  [370128045] = true,
  [371285309] = true,
  [371747176] = true,
  [373099971] = true,
  [373992209] = true,
  [375464076] = true,
  [376906978] = true,
  [377441783] = true,
  [378300460] = true,
  [380531592] = true,
  [380826421] = true,
  [382887933] = true,
  [383300191] = true,
  [383820245] = true,
  [383831743] = true,
  [385076405] = true,
  [385091599] = true,
  [386288617] = true,
  [386864836] = true,
  [388345076] = true,
  [388368281] = true,
  [388514142] = true,
  [389309549] = true,
  [389976598] = true,
  [390619274] = true,
  [390859742] = true,
  [391254142] = true,
  [391883003] = true,
  [393262271] = true,
  [393784097] = true,
  [394559373] = true,
  [399785738] = true,
  [400415944] = true,
  [402315353] = true,
  [402422678] = true,
  [403294525] = true,
  [403523968] = true,
  [404197159] = true,
  [404821023] = true,
  [405106564] = true,
  [405195631] = true,
  [406115331] = true,
  [410661208] = true,
  [410927270] = true,
  [412450625] = true,
  [414220953] = true,
  [416387642] = true,
  [418577813] = true,
  [420373971] = true,
  [421027913] = true,
  [423712988] = true,
  [425231790] = true,
  [425709647] = true,
  [426141793] = true,
  [427230989] = true,
  [427564289] = true,
  [429204044] = true,
  [430161702] = true,
  [431547948] = true,
  [433565026] = true,
  [443170125] = true,
  [443554774] = true,
  [443704255] = true,
  [443832784] = true,
  [444960922] = true,
  [448033777] = true,
  [448505146] = true,
  [450616054] = true,
  [451315638] = true,
  [451630275] = true,
  [453231830] = true,
  [454213459] = true,
  [455881754] = true,
  [456269554] = true,
  [460516848] = true,
  [462945885] = true,
  [464649877] = true,
  [465819537] = true,
  [467918236] = true,
  [472824805] = true,
  [473638965] = true,
  [474960944] = true,
  [479785927] = true,
  [484744412] = true,
  [487189672] = true,
  [488922622] = true,
  [493268125] = true,
  [493364216] = true,
  [494035521] = true,
  [494673341] = true,
  [496315433] = true,
  [498155523] = true,
  [499372817] = true,
  [503881046] = true,
  [504953154] = true,
  [506500547] = true,
  [506582077] = true,
  [507288245] = true,
  [507859417] = true,
  [510640785] = true,
  [513990878] = true,
  [514693965] = true,
  [515118030] = true,
  [516189585] = true,
  [520447333] = true,
  [520941702] = true,
  [523768824] = true,
  [523822201] = true,
  [524928549] = true,
  [525447723] = true,
  [527197647] = true,
  [527380052] = true,
  [527547368] = true,
  [528198848] = true,
  [528366610] = true,
  [529694267] = true,
  [530142745] = true,
  [535261557] = true,
  [536073086] = true,
  [537097293] = true,
  [538352815] = true,
  [539843974] = true,
  [542140359] = true,
  [542815141] = true,
  [543289025] = true,
  [545486373] = true,
  [545488383] = true,
  [545488951] = true,
  [547413870] = true,
  [547928075] = true,
  [551159949] = true,
  [551617982] = true,
  [554669390] = true,
  [555234349] = true,
  [555728036] = true,
  [556584954] = true,
  [556848305] = true,
  [557333522] = true,
  [558426242] = true,
  [558577856] = true,
  [559727387] = true,
  [565343044] = true,
  [566349043] = true,
  [568986649] = true,
  [569270849] = true,
  [570144340] = true,
  [571147736] = true,
  [581823000] = true,
  [588262162] = true,
  [592455666] = true,
  [596687652] = true,
  [597747103] = true,
  [602649352] = true,
  [605665639] = true,
  [605907414] = true,
  [607277007] = true,
  [608088805] = true,
  [613221771] = true,
  [614769344] = true,
  [618760566] = true,
  [619475530] = true,
  [622190606] = true,
  [623047860] = true,
  [624123152] = true,
  [626029629] = true,
  [627848713] = true,
  [628215181] = true,
  [632486334] = true,
  [632504200] = true,
  [637178113] = true,
  [637599795] = true,
  [637600142] = true,
  [637601170] = true,
  [638059706] = true,
  [638131233] = true,
  [638163836] = true,
  [639783684] = true,
  [640135153] = true,
  [641905330] = true,
  [642155824] = true,
  [642380660] = true,
  [645052596] = true,
  [645134231] = true,
  [649148591] = true,
  [656200070] = true,
  [657052337] = true,
  [657652739] = true,
  [658914035] = true,
  [659410514] = true,
  [660604957] = true,
  [662640177] = true,
  [664068164] = true,
  [664094593] = true,
  [674729667] = true,
  [678243606] = true,
  [678762109] = true,
  [681525566] = true,
  [688166688] = true,
  [691326201] = true,
  [693268761] = true,
  [696079933] = true,
  [696287540] = true,
  [696327300] = true,
  [696335526] = true,
  [700096705] = true,
  [701999003] = true,
  [704839260] = true,
  [705784414] = true,
  [709586641] = true,
  [711523291] = true,
  [711734248] = true,
  [718794513] = true,
  [726711975] = true,
  [729518865] = true,
  [729521102] = true,
  [729987173] = true,
  [731528656] = true,
  [731545469] = true,
  [733997332] = true,
  [734373712] = true,
  [734755277] = true,
  [738060541] = true,
  [744499858] = true,
  [757322602] = true,
  [758583605] = true,
  [760330296] = true,
  [763202085] = true,
  [763273781] = true,
  [765765620] = true,
  [767909208] = true,
  [767909994] = true,
  [768103196] = true,
  [776253532] = true,
  [781046903] = true,
  [782091413] = true,
  [336002799] = true,
  [82740213] = true,
  [38895818] = true,
  [104694802] = true,
  [55817432] = true,
  [697730551] = true,
  [203785520] = true,
  [20422572] = true,
  [216236086] = true,
  [760234378] = true,
  [513770872] = true,
  [171997699] = true,
  [633011132] = true,
  [57743240] = true,
  [62377894] = true,
  [142325768] = true,
  [30171443] = true,
  [74965049] = true,
  [613269431] = true,
  [277158608] = true,
  [207571603] = true,
  [633011132] = true,
  [301820785] = true,
  [393704994] = true,
  [396809945] = true,
  [513770872] = true,
  [171997699] = true,
  [57743240] = true,
  [62377894] = true,
  [185818278] = true,
  [77487987] = true,
  [414539857] = true,
  [413054194] = true,
  [247494558] = true,
  [504615188] = true,
  [76211974] = true,
  [739217654] = true,
  [85781606] = true,
  [760234378] = true,
  [514722902] = true,
  [499597319] = true,
  [758617419] = true,
  [630705310] = true,
  [784363540] = true,
  [209059177] = true,
  [26382259] = true,
  [116940575] = true,
  [279602860] = true,
  [595599490] = true,
  [271912536] = true,
  [366963066] = true,
  [56137924] = true,
  [514722902] = true,
  [53543604] = true,
  [489862871] = true,
  [132389985] = true,
  [822017737] = true,
  [79445008] = true,
  [832805057] = true,
  [420356400] = true,
  [431580251] = true,
  [91704530] = true,
  [715558656] = true,
  [396857727] = true,
  [178958851] = true,
  [550936625] = true,
  [174982636] = true,
  [467914649] = true,
  [671568319] = true,
  [544895268] = true,
  [108682117] = true,
  [644690702] = true,
  [198305081] = true,
  [127739279] = true,
  [504965847] = true,
  [79245228] = true,
  [738951520] = true,
  [14011451] = true,
  [6276318] = true,
  [132389985] = true,
  [69378794] = true,
  [107690234] = true,
  [753462376] = true,
  [132911266] = true,
  [298932693] = true,
  [304479550] = true,
  [1473078] = true,
  [739217654] = true,
  [598078764] = true,
  [53543604] = true,
  [676099947] = true,
  [535426521] = true,
  [76211974] = true,
  [136534240] = true,
  [527297485] = true,
  [279456004] = true,
  [651291507] = true,
  [320442958] = true,
  [245137337] = true,
  [627421724] = true,
  [261413255] = true,
  [79445601] = true,
  [494089277] = true,
  [93932374] = true,
  [56664970] = true,
  [676075613] = true,
  [699233817] = true,
  [671490051] = true,
  [661101003] = true,
  [487605067] = true,
  [469139833] = true,
  [100258778] = true,
  [134166652] = true,
  [186284208] = true,
  [504803990] = true,
  [642202625] = true,
  [71769027] = true,
  [457280016] = true,
  [22715553] = true,
  [58242824] = true,
  [216509463] = true,
  [345001518] = true,
  [74426614] = true,
  [91661376] = true,
  [59194427] = true,
  [185518743] = true,
  [808342345] = true,
  [656048916] = true,
  [6666] = true,
  [1110] = true,
  [775768534] = true,
  [791299338] = true,
  [793466563] = true,
  [828615427] = true,
  [782794093] = true,
  [366324101] = true,
  [792748382] = true,
  [814199043] = true,
  [773530702] = true,
  [788362988] = true,
  [780540938] = true,
  [791195159] = true,
  [780124177] = true,
  [780791750] = true,
  [791243251] = true,
  [757656639] = true,
  [786963214] = true,
  [786827279] = true,
  [322643850] = true,
  [613269413] = true,
  [133485747] = true,
  [41369917] = true,
  [185818278] = true,
  [602238357] = true,
  [41380706] = true,
  [207571603] = true,
  [761546965] = true,
  [583458140] = true,
  [701452202] = true,
  [544641580] = true,
  [794205582] = true,
  [85811892] = true,
  [63737585] = true,
  [70023204] = true,
  [25931262] = true,
  [129994347] = true,
  [507864964] = true,
  [822140724] = true,
  [1211281] = true,
  [773705668] = true,
  [380116721] = true,
  [602899982] = true,
  [283184556] = true,
  [109234241] = true,
  [591710825] = true,
  [196370847] = true,
  [42029150] = true,
  [638729276] = true,
  [223749615] = true,
  [789917908] = true,
  [644268241] = true,
  [216210853] = true,
  [169970298] = true,
  [65123159] = true,
  [80548130] = true,
  [672177742] = true,
  [581699430] = true,
  [75397767] = true,
  [362560197] = true,
  [465971874] = true,
  [761546965] = true,
  [69535818] = true,
  [102244046] = true,
  [263511481] = true,
  [79003984] = true,
  [100324484] = true,
  [176114804] = true,
  [389449967] = true,
  [149043317] = true,
  [146312506] = true,
  [43509897] = true,
  [702274997] = true,
  [377805412] = true,
  [789758207] = true,
  [422241490] = true,
  [36813610] = true,
  [229083550] = true,
  [252130908] = true,
  [617173689] = true,
  [568059603] = true,
  [463289236] = true,
  [445825607] = true,
  [650192879] = true,
  [712206543] = true,
  [164472560] = true,
  [100610749] = true,
  [10227228] = true,
  [126168094] = true,
  [131855527] = true,
  [167943318] = true,
  [171997699] = true,
  [189195938] = true,
  [20387489] = true,
  [216210853] = true,
  [233354883] = true,
  [237564602] = true,
  [252130908] = true,
  [290910356] = true,
  [295855469] = true,
  [322643850] = true,
  [334182209] = true,
  [334403109] = true,
  [347837049] = true,
  [781610664] = true,
  [349030437] = true,
  [269438105] = true,
  [691326201] = true,
  [169214341] = true,
  [789758207] = true,
  [187587800] = true,
  [807554747] = true,
  [42344129] = true,
  [256764267] = true,
  [346247788] = true,
  [761546965] = true,
  [823458485] = true,
  [271883925] = true,
  [612148030] = true,
  [64714474] = true,
  [722118750] = true,
  [617876948] = true,
  [207571603] = true,
  [633011132] = true,
  [301820785] = true,
  [393704994] = true,
  [304479550] = true,
  [705458224] = true,
  [223730168] = true,
  [218162830] = true,
  [68536440] = true,
  [390773009] = true,
  [200603653] = true,
  [513770872] = true,
  [171997699] = true,
  [633011132] = true,
  [57743240] = true,
  [62377894] = true,
  [142325768] = true,
  [132389985] = true,
  [840037733] = true,
  [837702506] = true,
  [114092637] = true,
  [32451177] = true,
  [91120461] = true,
  [850155700] = true,
  [111162898] = true,
  [42511922] = true,
  [99717188] = true,
  [737551187] = true,
  [355024322] = true,
  [233881356] = true,
  [743334988] = true,
  [207571603] = true,
  [547102292] = true,
  [55372352] = true,
  [70181477] = true,
  [559307583] = true,
  [213349303] = true,
  [128851843] = true,
  [106458375] = true,
  [19375663] = true,
  [118809488] = true,
  [45716054] = true,
  [114092637] = true,
  [90769958] = true,
  [114092637] = true,
  [44720055] = true,
  [44720055] = true,
  [578334874] = true,
  [83307660] = true,
  [65593443] = true,
  [114092637] = true,
  [47298072] = true,
  [85811892] = true,
  [40636486] = true,
  [409401104] = true,
  [422335439] = true,
  [431780856] = true,
  [46286511] = true,
  [463289236] = true,
  [4669435] = true,
  [483373803] = true,
  [49302300] = true,
  [502496036] = true,
  [507015945] = true,
  [512437627] = true,
  [513296554] = true,
  [516588074] = true,
  [518178064] = true,
  [288834476] = true,
  [54233576] = true,
  [557113097] = true,
  [590485209] = true,
  [596453605] = true,
  [597450768] = true,
  [597530072] = true,
  [598382999] = true,
  [614337016] = true,
  [62639965] = true,
  [644759274] = true,
  [838800451] = true,
  [781781563] = true,
  [376090697] = true,
  [128792467] = true,
  [475023090] = true,
  [849801834] = true,
  [567465206] = true,
  [850155700] = true,
  [475023090] = true,
  [150585420] = true,
  [699631486] = true,
  [70802641] = true,
  [761546965] = true,
  [76165970] = true,
  [765927744] = true,
  [78147649] = true,
  [781610664] = true,
  [79301306] = true,
  [80932027] = true,
  [81096914] = true,
  [831770145] = true,
  [84529480] = true,
  [85579079] = true,
  [85811892] = true,
  [87160257] = true,
  [94411695] = true,
  [294818204] = true,
  [79681417] = true,
  [99980969] = true,
  [362560197] = true,
  [92708428] = true,
  [69350820] = true,
  [321824097] = true,
  [343418192] = true,
  [62287480] = true,
  [167675880] = true,
  [80684928] = true,
  [259458601] = true,
  [365063517] = true,
  [216836791] = true,
  [199807199] = true,
  [236125316] = true,
  [646267596] = true,
  [38815302] = true,
  [317012151] = true,
  [319821124] = true,
  [163275829] = true,
  [235083309] = true,
  [80085187] = true,
  [403333454] = true,
  [329593417] = true,
  [130420417] = true,
  [432881311] = true,
  [452482888] = true,
  [261567947] = true,
  [111287224] = true,
  [198098341] = true,
  [341953786] = true,
  [525122011] = true,
  [605385958] = true,
  [189683261] = true,
  [681477623] = true,
  [678762109] = true,
  [139762927] = true,
  [517884198] = true,
  [112339114] = true,
  [55617047] = true,
  [288834476] = true,
  [294818204] = true,
  [28295095] = true,
  [699631486] = true,
  [237564602] = true,
  [134281907] = true,
  [388784862] = true,
  [502714231] = true,
  [502714231] = true,
  [518178064] = true,
  [822690683] = true,
  [65593443] = true,
  [366443406] = true,
  [372098274] = true,
  [22744588] = true,
  [37291030] = true,
  [163275829] = true,
  [163275829] = true,
  [578999248] = true,
  [65593443] = true,
  [130668658] = true,
  [10227228] = true,
  [107516690] = true,
  [108787542] = true,
  [154968179] = true,
  [165524780] = true,
  [187267160] = true,
  [19754770] = true,
  [198127906] = true,
  [199106974] = true,
  [20387489] = true,
  [207891410] = true,
  [209703653] = true,
  [21170804] = true,
  [223704615] = true,
  [280027684] = true,
  [283184556] = true,
  [305567098] = true,
  [311371071] = true,
  [317582290] = true,
  [335524406] = true,
  [341931180] = true,
  [347237307] = true,
  [35271924] = true,
  [356849441] = true,
  [36405151] = true,
  [369203739] = true,
  [369320607] = true,
  [376064895] = true,
  [376137307] = true,
  [37971372] = true,
  [381949186] = true,
  [383907040] = true,
  [386835041] = true,
  [389449967] = true,
  [409401104] = true,
  [41221021] = true,
  [43461242] = true,
  [457031260] = true,
  [4669435] = true,
  [484759860] = true,
  [507756571] = true,
  [23600502] = true,
  [508856499] = true,
  [513296554] = true,
  [545883559] = true,
  [557113097] = true,
  [560463913] = true,
  [56853586] = true,
  [590485209] = true,
  [59100209] = true,
  [598382999] = true,
  [614337016] = true,
  [62381094] = true,
  [62639965] = true,
  [644776863] = true,
  [650705830] = true,
  [651501176] = true,
  [652192222] = true,
  [67438306] = true,
  [677707754] = true,
  [68430949] = true,
  [69535818] = true,
  [760797041] = true,
  [777719105] = true,
  [781184104] = true,
  [781734535] = true,
  [80753963] = true,
  [815523021] = true,
  [827047287] = true,
  [827196057] = true,
  [832174462] = true,
  [838308096] = true,
  [840037733] = true,
  [85811892] = true,
  [87160257] = true,
  [87338586] = true,
  [91804304] = true,
  [94260076] = true,
  [238298357] = true,
  [78898543] = true,
  [701452202] = true,
  [218007622] = true,
  [523669241] = true,
  [88501105] = true,
  [606653888] = true,
  [110980686] = true,
  [554274694] = true,
  [149182385] = true,
  [108570249] = true,
  [203350580] = true,
  [330107510] = true,
  [77000031] = true,
  [27390799] = true,
  [482611879] = true,
  [91993491] = true,
  [252083294] = true,
  [417655281] = true,
  [225022458] = true,
  [212906097] = true,
  [864141360] = true,
  [636867924] = true,
  [238187954] = true,
  [155326086] = true,
  [638100119] = true,
  [277937212] = true,
  [839251741] = true,
  [823634916] = true,
  [508499777] = true,
  [460005736] = true,
  [743334988] = true,
  [728722127] = true,
  [521273599] = true,
  [40388191] = true,
  [159161151] = true,
  [15220867] = true,
  [504982739] = true,
  [370323807] = true,
  [262994441] = true,
  [512437627] = true,
  [374197747] = true,
  [73624045] = true,
  [41532418] = true,
  [508238056] = true,
  [336208683] = true,
  [238788958] = true,
  [505657868] = true,
  [50050505] = true,
  [106639706] = true,
  [109447866] = true,
  [276008883] = true,
  [480487031] = true,
  [179122234] = true,
  [703013222] = true,
  [77843989] = true,
  [123377674] = true,
  [526700626] = true,
  [71235805] = true,
  [109447866] = true,
  [447845141] = true,
  [27369647] = true,
  [350973504] = true,
  [350973504] = true,
  [276008883] = true,
  [341800092] = true,
  [320350518] = true,
  [87466303] = true,
  [296205067] = true,
  [362887125] = true,
  [30236610] = true,
  [393704994] = true,
  [821864963] = true,
  [480897510] = true,
  [122400159] = true,
  [522641657] = true,
  [863713694] = true,
  [153910218] = true,
  [590385615] = true,
  [277222555] = true,
  [197441129] = true,
  [897907663] = true,
  [362560197] = true,
  [99806088] = true,
  [130885471] = true,
  [505416875] = true,
  [77281918] = true,
  [284395217] = true,
  [645322286] = true,
  [607395749] = true,
  [416923160] = true,
  [620839974] = true,
  [575725277] = true,
  [149116874] = true,
  [485612644] = true,
  [261478131] = true,
  [673791645] = true,
  [252083294] = true,
  [918052443] = true,
  [917676928] = true,
  [393756924] = true,
  [414055724] = true,
  [441212959] = true,
  [256694488] = true,
  [793321307] = true,
  [863792469] = true,
  [540135230] = true,
  [785927769] = true,
  [193891289] = true,
  [761519127] = true,
  [328675] = true,
  [246932253] = true,
  [427211166] = true,
  [270395629] = true,
  [906393225] = true,
  [67611919] = true,
  [886600248] = true,
  [896372710] = true,
  [34538940] = true,
  [480897510] = true,
  [592556961] = true,
  [708659150] = true,
  [639195528] = true,
  [872702380] = true,
  [154578282] = true,
  [632486334] = true,
  [539563721] = true,
  [530106059] = true,
  [358197372] = true,
  [471132331] = true,
  [84351529] = true,
  [665373583] = true,
  [584663268] = true,
  [777612717] = true,
  [250129950] = true,
  [836299788] = true,
  [45578260] = true,
  [917824725] = true,
  [67861841] = true,
  [337475874] = true,
  [22453305] = true,
  [222585925] = true,
  [122400159] = true,
  [313213524] = true,
  [151422408] = true,
  [67861841] = true,
  [917824715] = true,
  [86970724] = true,
  [714366175] = true,
  [470197675] = true,
  [583545152] = true,
  [686475060] = true,
  [681129689] = true,
  [816214910] = true,
  [173622160] = true,
  [744263118] = true,
  [314010613] = true,
  [630491470] = true,
  [692971200] = true,
  [517385762] = true,
  [22666511] = true,
  [34559060] = true,
  [37043071] = true,
  [39342955] = true,
  [45434863] = true,
  [52206368] = true,
  [63344393] = true,
  [73339288] = true,
  [73405657] = true,
  [92610779] = true,
  [97891789] = true,
  [112568147] = true,
  [120866861] = true,
  [128131498] = true,
  [128959084] = true,
  [142435419] = true,
  [151359117] = true,
  [164201960] = true,
  [166952260] = true,
  [168356076] = true,
  [173562802] = true,
  [173740318] = true,
  [179895593] = true,
  [183881502] = true,
  [186553452] = true,
  [202838932] = true,
  [210996084] = true,
  [223235949] = true,
  [234269108] = true,
  [244073994] = true,
  [248176680] = true,
  [249871317] = true,
  [256944702] = true,
  [286811881] = true,
  [305194515] = true,
  [305772500] = true,
  [325568969] = true,
  [333663381] = true,
  [333690107] = true,
  [343201124] = true,
  [343661595] = true,
  [344021555] = true,
  [351585293] = true,
  [356851318] = true,
  [368366596] = true,
  [386355016] = true,
  [390491198] = true,
  [396853805] = true,
  [403851890] = true,
  [443397459] = true,
  [451496303] = true,
  [493433035] = true,
  [513947978] = true,
  [525007867] = true,
  [533481396] = true,
  [535678257] = true,
  [554515720] = true,
  [572895306] = true,
  [573497991] = true,
  [585513878] = true,
  [589749142] = true,
  [599213152] = true,
  [607699126] = true,
  [610418896] = true,
  [610616707] = true,
  [615000776] = true,
  [623173233] = true,
  [629701324] = true,
  [645052584] = true,
  [645093560] = true,
  [645976453] = true,
  [668092809] = true,
  [743002408] = true,
  [768063576] = true,
  [791062307] = true,
  [845164719] = true,
  [872573526] = true,
  [903805855] = true,
  [774574424] = true,
  [860860647] = true,
  [89212096] = true,
  [611278540] = true,
  [138883474] = true,
  [232104594] = true,
  [185111813] = true,
  [699582612] = true,
  [361803734] = true,
  [452341624] = true,
  [688735488] = true,
  [398269583] = true,
  [462357424] = true,
  [482714748] = true,
  [546897508] = true,
  [577528825] = true,
  [767256129] = true,
  [621696381] = true,
  [255082686] = true,
  [49425072] = true,
  [93562132] = true,
  [293834998] = true,
  [686540804] = true,
  [235442295] = true,
  [540728142] = true,
  [108173224] = true,
  [330588576] = true,
  [708374255] = true,
  [286463833] = true,
  [673295381] = true,
  [645999715] = true,
  [658763027] = true,
  [190417001] = true,
  [443945571] = true,
  [394486362] = true,
  [225039886] = true,
  [402648664] = true,
  [845496602] = true,
  [874497536] = true,
  [910679000] = true,
  [35138206] = true,
  [75569485] = true,
  [205923800] = true,
  [262964506] = true,
  [46099005] = true,
  [456349529] = true,
  [558232497] = true,
  [299747668] = true,
  [86540790] = true,
  [86278719] = true,
  [495737101] = true,
  [138569943] = true,
  [130685587] = true,
  [900587973] = true,
  [76210454] = true,
  [129321761] = true,
  [569391975] = true,
  [817338134] = true,
  [757759074] = true,
  [700138287] = true,
  [430646618] = true,
  [42941239] = true,
  [1217902719] = true,
  [518027780] = true,
  [67606708] = true,
  [773035098] = true,
  [61605401] = true,
  [365535939] = true,
  [264981761] = true,
  [798451427] = true,
  [124012659] = true,
  [134426419] = true,
  [579348754] = true,
  [748230562] = true,
  [537703665] = true,
  [585190800] = true,
  [534677588] = true,
  [138254029] = true,
  [767367221] = true
}
return class.define("DeveloperSvr", {
  hash = {},
  Uin = {
    get = function(self)
      return AccountManager.account.Uin
    end
  },
  CheckUinMapID = function(self, Uin, MapID)
    do
      local n1 = tonumber(Uin)
      local n2 = tonumber(MapID)
      local mapui = n2 % math.pow(2, 32)
      if n1 ~= mapui then
        return ErrorCode.DEV_MAPSTORE_UIN_MAPID_NOT_MATCH, string.format(" %d ~= %d in %d ", n1, mapui, n2)
      end
    end
    return ErrorCode.OK
  end,
  mapstore_clear_cache = function(self, Uin, MapID)
    local hash = self.hash
    local seq = string.format("mapstore.%s.%s", tostring(Uin), tostring(MapID))
    hash[seq] = nil
  end,
  mapstore_info = function(self, Uin, MapID, Force)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    local hash = self.hash
    local seq = string.format("mapstore.%s.%s", tostring(Uin), tostring(MapID))
    if not Force and hash[seq] then
      return unpack(hash[seq])
    end
    local env = utils.env
    if env == 0 then
    else
    end
    local code, info = self.cluster.shopsvr.dev_mapstore_info(Uin, MapID)
    if code == ErrorCode.MYSQL_NOT_EXIST then
      hash[seq] = {code}
      return code
    end
    if code ~= ErrorCode.OK then
      return code
    end
    local store = class.MapStore.new(self)
    store.data = info
    hash[seq] = {
      ErrorCode.OK,
      store
    }
    return ErrorCode.OK, store
  end,
  check_developer = function(self, Uin)
    local code = self:developer_info(Uin)
    return code
  end,
  mapstore_get_itemlist = function(self, Uin, MapID, Force)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    local code, store = self:mapstore_info(Uin, MapID, Force)
    if code ~= ErrorCode.OK then
      return code
    end
    return ErrorCode.OK, table.clone(store:get_itemlist())
  end,
  mapstore_set_iteminfo = function(self, Uin, MapID, Info)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("set_iteminfo", Info)
  end,
  mapstore_set_iteminfo_list = function(self, Uin, MapID, List)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("set_iteminfo_list", List)
  end,
  mapstore_rm_iteminfo = function(self, Uin, MapID, ItemID)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("rm_iteminfo", ItemID)
  end,
  mapstore_rm_iteminfo_list = function(self, Uin, MapID, ItemIDList)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("rm_iteminfo_list", ItemIDList)
  end,
  mapstore_get_itemgroup_list = function(self, Uin, MapID, Force)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    local code, store = self:mapstore_info(Uin, MapID, Force)
    if code ~= ErrorCode.OK then
      return code
    end
    return ErrorCode.OK, table.clone(store:get_itemgroup_list())
  end,
  mapstore_add_itemgroup = function(self, Uin, MapID, Info)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("add_itemgroup", Info)
  end,
  mapstore_set_itemgroup_list = function(self, Uin, MapID, List)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("set_itemgroup_list", List)
  end,
  mapstore_rm_itemgroup = function(self, Uin, MapID, ItemGroupID)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("rm_itemgroup", ItemGroupID)
  end,
  mapstore_rm_itemgroup_list = function(self, Uin, MapID, list)
    MapID = tostring(MapID)
    do
      local code, msg = self:CheckUinMapID(Uin, MapID)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    do
      local account = AccountManager.account
      if account.Uin ~= Uin then
        return ErrorCode.FAILED, "\229\189\147\229\137\141\229\184\144\229\143\183\229\191\133\233\161\187\230\152\175\229\156\176\229\155\190\228\189\156\232\128\133"
      end
    end
    local code, store = self:mapstore_info(Uin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    return store:remote_call("rm_itemgroup_list", list)
  end,
  mapstore_check_locked = function(self, Uin, MapID, force)
    local code, store = self:mapstore_info(Uin, MapID, Force)
    if code ~= ErrorCode.OK then
      return code
    end
    return ErrorCode.OK, store.IsLocked
  end,
  mapbag_info = function(self, MapID, Force)
    MapID = tostring(MapID)
    local hash = self.hash
    local Uin = self.Uin
    local seq = string.format("mapbag.%s.%s", tostring(Uin), tostring(MapID))
    if not Force and hash[seq] then
      return unpack(hash[seq])
    end
    local code, info = self.cluster.shopsvr.dev_mapbag_info(MapID)
    if code == ErrorCode.MYSQL_NOT_EXIST then
      hash[seq] = {code}
      return code
    end
    if code ~= ErrorCode.OK then
      return code
    end
    local bag = class.MapBag.new(self)
    bag.data = info
    hash[seq] = {
      ErrorCode.OK,
      bag
    }
    return ErrorCode.OK, bag
  end,
  mapbag_get_itemlist = function(self, AuthorUin, MapID, Force)
    MapID = tostring(MapID)
    local code, bag = self:mapbag_info(MapID, Force)
    if code ~= ErrorCode.OK then
      return code
    end
    return ErrorCode.OK, table.clone(bag:get_itemlist())
  end,
  mapbag_buy_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, RoomID, extend_data)
    MapID = tostring(MapID)
    local code, bag = self:mapbag_info(MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local code, store = self:mapstore_info(AuthorUin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local MapStoreVersion = store.Version
    local MapBagVersion = bag.Version
    local MapStudio = mapservice.curMapStudio
    local code = AccountManager:remote_call("shopsvr", "dev_item_buy", {
      HostUin = HostUin,
      AuthorUin = AuthorUin,
      MapID = MapID,
      ItemID = ItemID,
      ItemNum = ItemNum,
      Studio = MapStudio
    }, {
      MapID = MapID,
      MapStoreVersion = MapStoreVersion,
      MapBagVersion = MapBagVersion,
      RoomID = RoomID or "",
      extend_data = extend_data or {}
    })
    if code ~= ErrorCode.OK then
      if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH or code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
        if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH then
          local synccode = self:mapstore_info(AuthorUin, MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        if code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
          local synccode = self:mapbag_info(MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        local code, bag = self:mapbag_info(MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local code, store = self:mapstore_info(AuthorUin, MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local MapStoreVersion = store.Version
        local MapBagVersion = bag.Version
        local code = AccountManager:remote_call("shopsvr", "dev_item_buy", {
          HostUin = HostUin,
          AuthorUin = AuthorUin,
          MapID = MapID,
          ItemID = ItemID,
          ItemNum = ItemNum,
          Studio = MapStudio
        }, {
          MapID = MapID,
          MapStoreVersion = MapStoreVersion,
          MapBagVersion = MapBagVersion,
          RoomID = RoomID or "",
          extend_data = extend_data or {}
        })
        if code ~= ErrorCode.OK then
          return code
        end
        return bag:item_buy(ItemID, ItemNum)
      elseif code == ErrorCode.DEV_MAP_NOT_SHARED then
        self:mapstore_clear_cache(AuthorUin, MapID)
        return code
      else
        return code
      end
    end
    return bag:item_buy(ItemID, ItemNum)
  end,
  mapbag_dev_ad_add_item_by_order = function(self, order_id)
    return ErrorCode.OK
  end,
  mapbag_dev_ad_buy_item_order = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, ItemDesc, AD_PosID, RoomID, extend_data)
    MapID = tostring(MapID)
    local code, bag = self:mapbag_info(MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local code, store = self:mapstore_info(AuthorUin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local MapStoreVersion = store.Version
    local MapBagVersion = bag.Version
    local MapStudio = mapservice.curMapStudio
    local code, info = AccountManager:remote_call("shopsvr", "dev_ad_buy_item_order", {
      HostUin = HostUin,
      AuthorUin = AuthorUin,
      MapID = MapID,
      ItemID = ItemID,
      ItemNum = ItemNum,
      ItemDesc = ItemDesc,
      Studio = MapStudio
    }, {
      MapID = MapID,
      MapStoreVersion = MapStoreVersion,
      MapBagVersion = MapBagVersion,
      AD_PosID = AD_PosID,
      RoomID = RoomID or "",
      extend_data = extend_data or {}
    })
    if code ~= ErrorCode.OK then
      if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH or code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
        if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH then
          local synccode = self:mapstore_info(AuthorUin, MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        if code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
          local synccode = self:mapbag_info(MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        local code, bag = self:mapbag_info(MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local code, store = self:mapstore_info(AuthorUin, MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local MapStoreVersion = store.Version
        local MapBagVersion = bag.Version
        local code, info = AccountManager:remote_call("shopsvr", "dev_ad_buy_item_order", {
          HostUin = HostUin,
          AuthorUin = AuthorUin,
          MapID = MapID,
          ItemID = ItemID,
          ItemNum = ItemNum,
          ItemDesc = ItemDesc,
          Studio = MapStudio
        }, {
          MapStoreVersion = MapStoreVersion,
          MapBagVersion = MapBagVersion,
          AD_PosID = AD_PosID,
          RoomID = RoomID or "",
          extend_data = extend_data or {}
        })
        if code ~= ErrorCode.OK then
          return code
        end
        return code, info
      elseif code == ErrorCode.DEV_MAP_NOT_SHARED then
        self:mapstore_clear_cache(AuthorUin, MapID)
        return code
      else
        return code
      end
    end
    return code, info
  end,
  mapbag_dev_ad_buy_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, ItemDesc, AD_PosID, RoomID, extend_data)
    MapID = tostring(MapID)
    local code, bag = self:mapbag_info(MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local code, store = self:mapstore_info(AuthorUin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local MapStoreVersion = store.Version
    local MapBagVersion = bag.Version
    local MapStudio = mapservice.curMapStudio
    local code = AccountManager:remote_call("shopsvr", "dev_ad_item_buy", {
      HostUin = HostUin,
      AuthorUin = AuthorUin,
      MapID = MapID,
      ItemID = ItemID,
      ItemNum = ItemNum,
      ItemDesc = ItemDesc,
      Studio = MapStudio
    }, {
      MapID = MapID,
      MapStoreVersion = MapStoreVersion,
      MapBagVersion = MapBagVersion,
      AD_PosID = AD_PosID,
      RoomID = RoomID or "",
      extend_data = extend_data or {}
    })
    if code ~= ErrorCode.OK then
      if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH or code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
        if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH then
          local synccode = self:mapstore_info(AuthorUin, MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        if code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
          local synccode = self:mapbag_info(MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        local code, bag = self:mapbag_info(MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local code, store = self:mapstore_info(AuthorUin, MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local MapStoreVersion = store.Version
        local MapBagVersion = bag.Version
        local code = AccountManager:remote_call("shopsvr", "dev_ad_item_buy", {
          HostUin = HostUin,
          AuthorUin = AuthorUin,
          MapID = MapID,
          ItemID = ItemID,
          ItemNum = ItemNum,
          ItemDesc = ItemDesc,
          Studio = MapStudio
        }, {
          MapStoreVersion = MapStoreVersion,
          MapBagVersion = MapBagVersion,
          AD_PosID = AD_PosID,
          RoomID = RoomID or "",
          extend_data = extend_data or {}
        })
        if code ~= ErrorCode.OK then
          return code
        end
        return bag:item_buy(ItemID, ItemNum)
      elseif code == ErrorCode.DEV_MAP_NOT_SHARED then
        self:mapstore_clear_cache(AuthorUin, MapID)
        return code
      else
        return code
      end
    end
    return bag:item_buy(ItemID, ItemNum)
  end,
  mapbag_dev_adpoint_buy_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, ItemDesc, RoomID, extend_data)
    MapID = tostring(MapID)
    local code, bag = self:mapbag_info(MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local code, store = self:mapstore_info(AuthorUin, MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local MapStoreVersion = store.Version
    local MapBagVersion = bag.Version
    local MapStudio = mapservice.curMapStudio
    local code = AccountManager:remote_call("shopsvr", "dev_adpoint_item_buy", {
      HostUin = HostUin,
      AuthorUin = AuthorUin,
      MapID = MapID,
      ItemID = ItemID,
      ItemNum = ItemNum,
      ItemDesc = ItemDesc,
      Studio = MapStudio
    }, {
      MapID = MapID,
      MapStoreVersion = MapStoreVersion,
      MapBagVersion = MapBagVersion,
      RoomID = RoomID or "",
      extend_data = extend_data or {}
    })
    if code ~= ErrorCode.OK then
      if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH or code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
        if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH then
          local synccode = self:mapstore_info(AuthorUin, MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        if code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
          local synccode = self:mapbag_info(MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        local code, bag = self:mapbag_info(MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local code, store = self:mapstore_info(AuthorUin, MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local MapStoreVersion = store.Version
        local MapBagVersion = bag.Version
        local code = AccountManager:remote_call("shopsvr", "dev_adpoint_item_buy", {
          HostUin = HostUin,
          AuthorUin = AuthorUin,
          MapID = MapID,
          ItemID = ItemID,
          ItemNum = ItemNum,
          ItemDesc = ItemDesc,
          Studio = MapStudio
        }, {
          MapStoreVersion = MapStoreVersion,
          MapBagVersion = MapBagVersion,
          RoomID = RoomID or "",
          extend_data = extend_data or {}
        })
        if code ~= ErrorCode.OK then
          return code
        end
        return bag:item_buy(ItemID, ItemNum)
      elseif code == ErrorCode.DEV_MAP_NOT_SHARED then
        self:mapstore_clear_cache(AuthorUin, MapID)
        return code
      else
        return code
      end
    end
    return bag:item_buy(ItemID, ItemNum)
  end,
  mapbag_consume_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum)
    MapID = tostring(MapID)
    local code, bag = self:mapbag_info(MapID)
    if code ~= ErrorCode.OK then
      return code
    end
    local code = AccountManager:remote_call("shopsvr", "dev_item_consume", {
      HostUin = HostUin,
      AuthorUin = AuthorUin,
      MapID = MapID,
      ItemID = ItemID,
      ItemNum = ItemNum
    }, {
      MapBagVersion = bag.Version
    })
    if code ~= ErrorCode.OK then
      if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH or code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
        if code == ErrorCode.DEV_MAPSTORE_NEED_REFRESH then
          local synccode = self:mapstore_info(AuthorUin, MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        if code == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
          local synccode = self:mapbag_info(MapID, "force")
          if synccode ~= ErrorCode.OK then
            return synccode
          end
        end
        local code, bag = self:mapbag_info(MapID)
        if code ~= ErrorCode.OK then
          return code
        end
        local code = AccountManager:remote_call("shopsvr", "dev_item_consume", {
          HostUin = HostUin,
          AuthorUin = AuthorUin,
          MapID = MapID,
          ItemID = ItemID,
          ItemNum = ItemNum
        }, {
          MapBagVersion = bag.Version
        })
        if code ~= ErrorCode.OK then
          return code
        end
        return bag:item_consume(ItemID, ItemNum)
      else
        return code
      end
    end
    return bag:item_consume(ItemID, ItemNum)
  end,
  developer_info = function(self, Uin, Force)
    local env = utils.env
    if env == 0 then
    else
    end
    local req_way = "logic"
    local account = AccountManager.account
    if account and account.svrinfo and account.svrinfo.runtime then
      print("developerinfo svrinfo=", account.svrinfo.runtime)
      local rate = account.svrinfo.runtime.req_dev_cfg
      local sum = 0
      if rate then
        for key, value in pairs(rate) do
          sum = sum + value
        end
        local random = math.random(1, sum)
        for key, value in pairs(rate) do
          random = random - value
          if random < 0 then
            req_way = key
            break
          end
        end
      end
    end
    print("req_way =", req_way)
    local hash = self.hash
    local seq = string.format("developer.%s", tostring(Uin))
    if Uin == (account and account.Uin) then
      local leveldb = account and account.leveldb
      local isdeveloper = leveldb and leveldb.isdeveloper
      if not isdeveloper then
        return ErrorCode.FAILED
      end
    end
    local env = utils.env
    local DevConfig = delegate(function()
      if env < 10 then
        return loadwwwcache("res.Developer")
      else
        return loadwwwcache("res.Developer_HW")
      end
    end)
    local time = os.time()
    if not Force and hash[seq] then
      local code, obj, reqtime = unpack(hash[seq])
      if code == ErrorCode.OK then
        return ErrorCode.OK, obj.data, DevConfig.Developer[obj.data.Level]
      elseif reqtime and type(reqtime) == "number" and time < reqtime + 43200 then
        return code
      end
    end
    if req_way == "http" then
      local requrl
      if env == 0 then
        local port = {
          6000,
          6010,
          6010,
          6010,
          6010,
          6020,
          6020,
          6020,
          6020,
          6030,
          6030,
          6030,
          6030,
          6040,
          6040,
          6040,
          6040,
          6050,
          6050,
          6050,
          6050
        }
        local port_idx = math.random(1, #port)
        requrl = "http://wskacchm.mini1.cn:" .. port[port_idx] .. "/miscquery/query_developer_info/?uin="
      elseif env == 1 then
        local port = {6000}
        local port_idx = math.random(1, #port)
        requrl = "http://120.24.63.165:" .. port[port_idx] .. "/miscquery/query_developer_info/?uin="
      elseif env == 10 then
        local port = {
          6000,
          6010,
          6010,
          6010,
          6010,
          6020,
          6020,
          6020,
          6020,
          6030,
          6030,
          6030,
          6030,
          6040,
          6040,
          6040,
          6040,
          6050,
          6050,
          6050,
          6050
        }
        local port_idx = math.random(1, #port)
        requrl = "http://47.88.17.6:" .. port[port_idx] .. "/miscquery/query_developer_info/?uin="
      end
      local ok, url = pcall(string.format, "%s%d", requrl, tonumber(Uin))
      print("dev_developer_info3 url=", url)
      if ok then
        local seq_rpc = gen_gid()
        ns_http.func.rpc_string(url, function(ret)
          threadpool:notify(seq_rpc, ErrorCode.OK, ret)
        end)
        local code, str = threadpool:wait(seq_rpc, 5)
        print("dev_developer_info3 code=", code, " str=", str)
        if code == ErrorCode.OK and str and type(str) == "string" then
          print("dev_developer_info before=", str)
          local result = JSON:decode(str)
          print("dev_developer_info after=", result)
          if result and result.code == ErrorCode.OK then
            local level = result and result.msg and result.msg.Level or 1
            print("dev_developer_info level=", level)
            local obj = class.Developer.new(self)
            obj.data = {
              Status = result.msg.Status,
              Level = result.msg.Level,
              Version = result.msg.Version
            }
            hash[seq] = {
              ErrorCode.OK,
              obj,
              time
            }
            return ErrorCode.OK, obj.data, DevConfig.Developer[obj.data.Level]
          elseif result.code == ErrorCode.MYSQL_NOT_EXIST then
            local obj = class.Developer.new(self)
            obj.data = {
              Status = 0,
              Level = 0,
              Version = 0
            }
            hash[seq] = {
              result.code,
              obj,
              time
            }
            return result.code
          end
        end
      end
    end
    local code, info = self.cluster.shopsvr.dev_developer_info(Uin)
    print("========== developer_info ", Uin, Force, "=>", {code, info}, " ", debug.traceback())
    if code == ErrorCode.MYSQL_NOT_EXIST then
      local obj = class.Developer.new(self)
      obj.data = {
        Status = 0,
        Level = 0,
        Version = 0
      }
      hash[seq] = {
        code,
        obj,
        time
      }
      return code
    end
    if code ~= ErrorCode.OK then
      return code
    end
    local obj = class.Developer.new(self)
    obj.data = info
    hash[seq] = {
      ErrorCode.OK,
      obj,
      time
    }
    return ErrorCode.OK, obj.data, obj.cfg
  end
}, class.ServiceBase)
