local handlers = require('summarize-watchlist.handlers')

-- Initialize operator
Operator = Operator or "yqRGaljOLb2IvKkYVa87Wdcc8m_4w6FI58Gej05gorA"

-- Initialize DB
SummarizeWatchlist = SummarizeWatchlist or {
    {
        username = "BTC_JackSparrow",
        user_id = "380546370"
    },
    {
        username = "BladeDefi",
        user_id = "1037440948215705614"
    },
    {
        username = "DeFiMidas",
        user_id = "1659146112823971841"
    },
    {
        username = "PizzinoMichael",
        user_id = "1395565196421132291"
    },
    {
        username = "saylor",
        user_id = "244647486"
    },
    {
        username = "CryptoYoda1338",
        user_id = "852256178021294080"
    },
    {
        username = "Pentosh1",
        user_id = "1138993163706753029"
    },
    {
        username = "rektcapital",
        user_id = "918122676195090433"
    },
    {
        username = "Ashcryptoreal",
        user_id = "3185716686"
    },
    {
        username = "MDBitcoin",
        user_id = "992650901470044160"
    },
    {
        username = "danieleripoll",
        user_id = "12692912"
    },
    {
        username = "danheld",
        user_id = "1598709350"
    },
    {
        username = "mattkratter",
        user_id = "1142932716"
    },
    {
        username = "MustStopMurad",
        user_id = "844304603336232960"
    },
    {
        username = "ColdBloodShill",
        user_id = "987343085251317760"
    },
    {
        username = "Rewkang",
        user_id = "1138033434"
    },
    {
        username = "TylerDurden",
        user_id = "1469851247133945856"
    },
    {
        username = "WatcherGuru",
        user_id = "1387497871751196672"
    },
    {
        username = "ZhuSu",
        user_id = "79714172"
    },
    {
        username = "tier10k",
        user_id = "2361601055"
    },
    {
        username = "DegenerateNews",
        user_id = "1505874016761831430"
    },
    {
        username = "TheCryptoDog",
        user_id = "887748030304329728"
    },
    {
        username = "ByzGeneral",
        user_id = "1098266607594455041"
    },
    {
        username = "BlurCrypto",
        user_id = "1343064447204667392"
    },
    {
        username = "blknoiz06",
        user_id = "973261472"
    },
    {
        username = "0xENAS",
        user_id = "1663502213870915584"
    },
    {
        username = "smileycapital",
        user_id = "1304552437487939585"
    },
    {
        username = "Evan_ss6",
        user_id = "279828819"
    },
    {
        username = "WazzCrypto",
        user_id = "869659857590288384"
    },
    {
        username = "Crypto_McKenna",
        user_id = "948974801737134080"
    },
    {
        username = "Timeless_Crypto",
        user_id = "952109977157668864"
    },
    {
        username = "coinmamba",
        user_id = "36691434"
    },
    {
        username = "kempsterrrr",
        user_id = "312788581"
    },
    {
        username = "leap_xyz",
        user_id = "1420433812253708300"
    },
    {
        username = "3LAU",
        user_id = "196277177"
    },
    {
        username = "notthreadguy",
        user_id = "1426732252768182281"
    },
    {
        username = "farokh",
        user_id = "3369243892"
    },
    {
        username = "shahh",
        user_id = "928060984379441152"
    },
    {
        username = "0xGumshoe",
        user_id = "1544712361457733632"
    },
    {
        username = "zeneca",
        user_id = "1370479673818427403"
    },
    {
        username = "cozypront",
        user_id = "885331587310735360"
    },
    {
        username = "IcedKnife",
        user_id = "618539620"
    },
    {
        username = "TheOnlyNom",
        user_id = "376951031"
    },
    {
        username = "aeyakovenko",
        user_id = "2327407569"
    },
    {
        username = "SolanaFndn",
        user_id = "1407411848446611459"
    },
    {
        username = "jemmmyjemm",
        user_id = "1153180409158488064"
    },
    {
        username = "PrimitiveMoney",
        user_id = "1319008189484912640"
    },
    {
        username = "SOLBigBrain",
        user_id = "1424905944857722887"
    },
    {
        username = "iamkadense",
        user_id = "872290782551527424"
    },
    {
        username = "armaniferrante",
        user_id = "276810355"
    },
    {
        username = "rajgokal",
        user_id = "101833150"
    },
    {
        username = "solana",
        user_id = "951329744804392960"
    },
    {
        username = "soleconomist",
        user_id = "1467897339532562437"
    },
    {
        username = "y2kappa",
        user_id = "2863704390"
    },
    {
        username = "weremeow",
        user_id = "17194296"
    },
    {
        username = "QwQiao",
        user_id = "712457848874086400"
    },
    {
        username = "SOL_mfer",
        user_id = "100325195"
    },
    {
        username = "knox_trades",
        user_id = "111653829"
    },
    {
        username = "SlorgoftheSlugs",
        user_id = "1335401336305750018"
    },
    {
        username = "Crypt0xG",
        user_id = "1360758151583178754"
    },
    {
        username = "_smkotaro",
        user_id = "1445786513128624131"
    },
    {
        username = "b1ackd0g",
        user_id = "410963515"
    },
    {
        username = "DavidTiczon",
        user_id = "837884551984730113"
    },
    {
        username = "kostascrypto",
        user_id = "553899490"
    },
    {
        username = "EmanAbio",
        user_id = "780566666790842368"
    },
    {
        username = "trevinvsnft",
        user_id = "3051960026"
    },
    {
        username = "BL0CKRUNNER",
        user_id = "1389689141777010694"
    },
    {
        username = "themoveguy",
        user_id = "1546213777351262209"
    },
    {
        username = "_smbrian",
        user_id = "1635610071538491394"
    },
    {
        username = "SuiChiefEcon",
        user_id = "270136466"
    },
    {
        username = "mosaicregressor",
        user_id = "1426660386510491650"
    },
    {
        username = "NefariiLightt",
        user_id = "1859879905"
    },
    {
        username = "samecwilliams",
        user_id = "409642632"
    },
    {
        username = "JonnyRingo711",
        user_id = "1363344241624109059"
    },
    {
        username = "allquantor",
        user_id = "2159362537"
    },
    {
        username = "Autonomous_Chad",
        user_id = "1778572745720111104"
    },
    {
        username = "PSkinnerTech",
        user_id = "67737008"
    },
    {
        username = "aoTheVentures",
        user_id = "1655691696095608832"
    },
    {
        username = "autonomous_af",
        user_id = "1777500373378322432"
    },
    {
        username = "arconnectio",
        user_id = "1559946771115163651"
    },
    {
        username = "permadumdum",
        user_id = "1779565999001346049"
    },
    {
        username = "ArweaveOasis",
        user_id = "1750723327315030016"
    },
    {
        username = "Weavers_Org",
        user_id = "1674118439680593925"
    },
    {
        username = "twilson63",
        user_id = "125307765"
    },
    {
        username = "zacxbt",
        user_id = "886765719391789057"
    },
    {
        username = "dcfgod",
        user_id = "1350996311777161219"
    },
    {
        username = "cobie",
        user_id = "2259434528"
    },
    {
        username = "aixbt_agent",
        user_id = "1852674305517342720"
    },
    {
        username = "ceterispar1bus",
        user_id = "68854969"
    },
    {
        username = "flipsidecrypto",
        user_id = "925712018937712640"
    },
    {
        username = "r89capital",
        user_id = "1458910555209547782"
    },
    {
        username = "0xmert_",
        user_id = "1309886201944473600"
    },
    {
        username = "AutismCapital",
        user_id = "1297651178256257024"
    }
}

-- Handlers
Handlers.add(
    'Summarize-Get-Accounts',
    Handlers.utils.hasMatchingTag("Action", "Summarize-Get-Accounts"),
    handlers.getAccounts
)

Handlers.add(
    'Summarize-Insert-Accounts',
    Handlers.utils.hasMatchingTag("Action", "Summarize-Insert-Accounts"),
    handlers.insertAccounts
)

Handlers.add(
    'Summarize-Remove-Account',
    Handlers.utils.hasMatchingTag("Action", "Summarize-Remove-Account"),
    handlers.removeAccount
)
