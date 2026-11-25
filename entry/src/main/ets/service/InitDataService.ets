import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { DatabaseHelper } from '../model/DatabaseHelper';
import { Constant } from '../common/Constant';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { Logger } from '../common/Logger';

const TAG: string = 'InitDataService';

export class SeedPoem {
  title: string;
  author: string;
  dynasty: string;
  content: string;
  notes: string;
  translation: string;

  constructor(title: string, author: string, dynasty: string, content: string, notes: string, translation: string) {
    this.title = title;
    this.author = author;
    this.dynasty = dynasty;
    this.content = content;
    this.notes = notes;
    this.translation = translation;
  }
}

const SEEDS: SeedPoem[] = [
  new SeedPoem('静夜思', '李白', '唐', '床前明月光，疑是地上霜。\n举头望明月，低头思故乡。',
    '疑：好像。举头：抬头。',
    '明亮的月光洒在床前，好像地上铺了一层白霜。抬起头来望着天上的明月，低下头不由得思念起远方的故乡。'),
  new SeedPoem('春晓', '孟浩然', '唐', '春眠不觉晓，处处闻啼鸟。\n夜来风雨声，花落知多少。',
    '晓：天亮。闻：听到。',
    '春天里睡得香甜不知不觉天已亮，醒来只听到处处鸟儿啼叫。想起昨夜的风雨声，不知打落了多少花。'),
  new SeedPoem('登鹳雀楼', '王之涣', '唐', '白日依山尽，黄河入海流。\n欲穷千里目，更上一层楼。',
    '依：沿着。穷：尽，使达到极点。',
    '太阳沿着远山渐渐落下，黄河向大海奔流。要想看到千里之外的风光，那就要再登上更高的一层楼。'),
  new SeedPoem('相思', '王维', '唐', '红豆生南国，春来发几枝。\n愿君多采撷，此物最相思。',
    '红豆：又名相思子。撷：摘取。',
    '红豆生长在南方，春天来了不知长出多少新枝。希望你多多采摘它，因为它最能寄托相思之情。'),
  new SeedPoem('咏鹅', '骆宾王', '唐', '鹅鹅鹅，曲项向天歌。\n白毛浮绿水，红掌拨清波。',
    '项：脖子的后部。拨：划动。',
    '鹅呀鹅，弯着脖子朝天唱歌。白色的羽毛浮在绿水上，红红的脚掌拨动着清清的水波。'),
  new SeedPoem('悯农（其二）', '李绅', '唐', '锄禾日当午，汗滴禾下土。\n谁知盘中餐，粒粒皆辛苦。',
    '锄禾：为禾苗除草。皆：都。',
    '正午时分在烈日下给禾苗锄草，汗水滴落到禾下的泥土里。有谁知道盘中的饭食，每一粒都饱含着农民的辛苦。'),
  new SeedPoem('清明', '杜牧', '唐', '清明时节雨纷纷，路上行人欲断魂。\n借问酒家何处有，牧童遥指杏花村。',
    '断魂：形容愁苦极深。遥指：指着远处。',
    '清明时节细雨纷纷，路上的行人愁苦得神魂凄迷。请问附近哪里有卖酒的小店？牧童抬手遥指杏花深处的村庄。'),
  new SeedPoem('望庐山瀑布', '李白', '唐', '日照香炉生紫烟，遥看瀑布挂前川。\n飞流直下三千尺，疑是银河落九天。',
    '香炉：香炉峰。九天：极高的天空。',
    '阳光照耀香炉峰升起紫色云烟，远看瀑布像白绢挂在山前。水流飞泻而下足有三千尺，好像是银河从高天上落了下来。'),
  new SeedPoem('早发白帝城', '李白', '唐', '朝辞白帝彩云间，千里江陵一日还。\n两岸猿声啼不住，轻舟已过万重山。',
    '白帝：白帝城。江陵：今湖北江陵。',
    '清晨告别彩云缭绕的白帝城，千里之外的江陵一日就可返还。两岸猿声还在耳边啼叫不停，轻快的小舟已穿过万重青山。'),
  new SeedPoem('绝句', '杜甫', '唐', '两个黄鹂鸣翠柳，一行白鹭上青天。\n窗含西岭千秋雪，门泊东吴万里船。',
    '含：窗框像口，框住景物。东吴：今江浙一带。',
    '两只黄鹂在翠绿的柳树间鸣叫，一行白鹭飞上蔚蓝的天空。窗外嵌着西岭千年的积雪，门前停着驶往东吴的万里航船。'),
  new SeedPoem('春望', '杜甫', '唐', '国破山河在，城春草木深。\n感时花溅泪，恨别鸟惊心。\n烽火连三月，家书抵万金。\n白头搔更短，浑欲不胜簪。',
    '烽火：指战事。抵：值。短：稀疏。',
    '国都沦陷山河依旧，城中春天草木繁盛。感伤时局见花落泪，恨别家人闻鸟惊心。战火连绵三月不断，一封家书抵得万金。白发越搔越稀疏，简直插不住发簪了。'),
  new SeedPoem('江雪', '柳宗元', '唐', '千山鸟飞绝，万径人踪灭。\n孤舟蓑笠翁，独钓寒江雪。',
    '绝：绝迹。蓑笠：蓑衣斗笠。',
    '群山中不见飞鸟踪影，所有小路都没有人的足迹。只有一叶小船上披蓑戴笠的老翁，独自在寒江雪中垂钓。'),
  new SeedPoem('枫桥夜泊', '张继', '唐', '月落乌啼霜满天，江枫渔火对愁眠。\n姑苏城外寒山寺，夜半钟声到客船。',
    '姑苏：苏州的别称。',
    '月亮西沉乌鸦啼叫寒霜满天，江边枫树和渔火伴着愁绪入眠。姑苏城外的寒山寺里，半夜的钟声传到了我的客船。'),
  new SeedPoem('游子吟', '孟郊', '唐', '慈母手中线，游子身上衣。\n临行密密缝，意恐迟迟归。\n谁言寸草心，报得三春晖。',
    '寸草心：小草嫩芽，比喻儿女心。三春晖：春天阳光，比喻母爱。',
    '慈爱的母亲手中飞针走线，为即将远行的儿子缝制衣衫。临行前细细地缝着，担心儿子迟迟不归。谁说小草的心意，能报答得了春天阳光的恩情？'),
  new SeedPoem('乐游原', '李商隐', '唐', '向晚意不适，驱车登古原。\n夕阳无限好，只是近黄昏。',
    '向晚：傍晚。近：快要。',
    '傍晚时分心情不畅快，驱车登上古老的乐游原。夕阳无限美好，只可惜已经接近黄昏。'),
  new SeedPoem('出塞', '王昌龄', '唐', '秦时明月汉时关，万里长征人未还。\n但使龙城飞将在，不教胡马度阴山。',
    '龙城飞将：指汉朝名将李广。阴山：北方山脉名。',
    '秦汉时的明月与边关至今仍在，出征万里的将士却还未归来。只要有龙城飞将李广那样的名将在，绝不让敌人的兵马越过阴山。'),
  new SeedPoem('芙蓉楼送辛渐', '王昌龄', '唐', '寒雨连江夜入吴，平明送客楚山孤。\n洛阳亲友如相问，一片冰心在玉壶。',
    '平明：清晨。冰心在玉壶：比喻心地纯洁。',
    '冷雨洒满江天的夜晚我来到吴地，清晨送走你只见楚山孤峙。洛阳的亲友若问起我的近况，就说我心如玉壶里的冰一样纯洁。'),
  new SeedPoem('送元二使安西', '王维', '唐', '渭城朝雨浥轻尘，客舍青青柳色新。\n劝君更尽一杯酒，西出阳关无故人。',
    '浥：湿润。阳关：古关名，在今甘肃。',
    '渭城清晨的细雨湿润了轻尘，旅店旁的杨柳愈加青翠清新。劝您再干了这杯酒吧，西出了阳关就再也见不到老朋友了。'),
  new SeedPoem('九月九日忆山东兄弟', '王维', '唐', '独在异乡为异客，每逢佳节倍思亲。\n遥知兄弟登高处，遍插茱萸少一人。',
    '茱萸：一种香草，重阳节佩戴可辟邪。',
    '独自在异乡作客，每逢佳节更加思念亲人。遥想兄弟们今天登高的时候，都插着茱萸，只少了我一个人。'),
  new SeedPoem('题西林壁', '苏轼', '宋', '横看成岭侧成峰，远近高低各不同。\n不识庐山真面目，只缘身在此山中。',
    '缘：因为。',
    '从正面看是连绵山岭，从侧面看是陡峭山峰，从远近高低各处看都不相同。认不清庐山的真正面目，只因为自己身处在这座山之中。'),
  new SeedPoem('饮湖上初晴后雨', '苏轼', '宋', '水光潋滟晴方好，山色空蒙雨亦奇。\n欲把西湖比西子，淡妆浓抹总相宜。',
    '潋滟：水波荡漾。西子：西施。',
    '晴天的水波荡漾正美丽，雨天的山色空蒙也奇妙。若把西湖比作美人西施，无论淡妆浓妆都恰到好处。'),
  new SeedPoem('念奴娇·赤壁怀古', '苏轼', '宋', '大江东去，浪淘尽，千古风流人物。\n故垒西边，人道是，三国周郎赤壁。\n乱石穿空，惊涛拍岸，卷起千堆雪。\n江山如画，一时多少豪杰。',
    '风流人物：杰出的人物。周郎：周瑜。',
    '长江滚滚向东流去，千古以来的杰出人物都被浪花淘尽。旧营垒的西边，人们说那就是三国周瑜大破曹兵的赤壁。陡峭的石壁直插云霄，惊涛骇浪拍打江岸，卷起千堆浪花。江山秀丽如画，那一时期涌现了多少豪杰。'),
  new SeedPoem('声声慢', '李清照', '宋', '寻寻觅觅，冷冷清清，凄凄惨惨戚戚。\n乍暖还寒时候，最难将息。\n三杯两盏淡酒，怎敌他、晚来风急！',
    '将息：休养。敌：抵挡。',
    '苦苦寻觅，却只感到冷冷清清，心中凄凄惨惨悲悲戚戚。天气刚刚转暖却又变冷的时候，最难调养休息。喝上三杯两盏淡酒，又怎能抵挡傍晚的急风？'),
  new SeedPoem('如梦令', '李清照', '宋', '常记溪亭日暮，沉醉不知归路。\n兴尽晚回舟，误入藕花深处。\n争渡，争渡，惊起一滩鸥鹭。',
    '藕花：荷花。争渡：奋力划船渡水。',
    '常记起那个溪边亭中游玩到日暮时分，沉醉其中忘了回家的路。尽兴后天晚才划船回去，误入了荷花丛深处。奋力划呀划，惊起满滩的沙鸥和白鹭。'),
  new SeedPoem('游园不值', '叶绍翁', '宋', '应怜屐齿印苍苔，小扣柴扉久不开。\n春色满园关不住，一枝红杏出墙来。',
    '屐齿：木屐底的齿印。柴扉：柴门。',
    '园主人大概是心疼木屐踩坏青苔，轻轻敲柴门却久久无人来开。可是满园的春色是关不住的，一枝红杏已经伸出墙外来。'),
  new SeedPoem('示儿', '陆游', '宋', '死去元知万事空，但悲不见九州同。\n王师北定中原日，家祭无忘告乃翁。',
    '九州同：天下统一。乃翁：你们的父亲，指陆游自己。',
    '本来知道人死之后万事皆空，只是为看不见全国统一而悲伤。宋军北定中原的那一天，家祭时别忘了告诉你们的父亲。'),
  new SeedPoem('秋夜将晓出篱门迎凉有感', '陆游', '宋', '三万里河东入海，五千仞岳上摩天。\n遗民泪尽胡尘里，南望王师又一年。',
    '河：黄河。岳：华山。遗民：沦陷区百姓。',
    '三万里长的黄河奔腾入海，五千仞高的华山直插云天。沦陷区百姓的泪水已在胡马扬尘中流干，年年南望王师北伐又盼了一年。'),
  new SeedPoem('小池', '杨万里', '宋', '泉眼无声惜细流，树阴照水爱晴柔。\n小荷才露尖尖角，早有蜻蜓立上头。',
    '泉眼：泉水出口。晴柔：晴天柔和的风光。',
    '泉眼悄然无声是舍不得细流，树荫映水是喜爱晴天柔和的风光。嫩嫩的荷叶刚刚露出尖尖的角，就已经有蜻蜓立在上头了。'),
  new SeedPoem('晓出净慈寺送林子方', '杨万里', '宋', '毕竟西湖六月中，风光不与四时同。\n接天莲叶无穷碧，映日荷花别样红。',
    '别样：特别，不一样。',
    '到底是六月的西湖，风光与其他时节大不相同。接天的莲叶一片碧绿无边，映在阳光下的荷花格外鲜红。'),
  new SeedPoem('村居', '高鼎', '清', '草长莺飞二月天，拂堤杨柳醉春烟。\n儿童散学归来早，忙趁东风放纸鸢。',
    '春烟：春天水泽草木蒸发的雾气。纸鸢：风筝。',
    '草木生长黄莺飞舞的二月春天，堤上的杨柳轻拂着春烟令人陶醉。孩子们放学回来得早，赶忙趁着东风放起了风筝。'),
  new SeedPoem('石灰吟', '于谦', '明', '千锤万凿出深山，烈火焚烧若等闲。\n粉骨碎身浑不怕，要留清白在人间。',
    '等闲：平常。清白：指石灰的洁白，比喻高洁品格。',
    '经过千锤万凿才走出深山，烈火焚烧也看作平常之事。即使粉身碎骨也毫不惧怕，只愿把清白留在人间。'),
  new SeedPoem('己亥杂诗', '龚自珍', '清', '浩荡离愁白日斜，吟鞭东指即天涯。\n落红不是无情物，化作春泥更护花。',
    '吟鞭：诗人的马鞭。落红：落花。',
    '离别的愁绪浩荡无边夕阳西斜，马鞭向东一指便是天涯。落花并不是无情之物，化作春泥还要护佑新花。'),
  new SeedPoem('观书有感', '朱熹', '宋', '半亩方塘一鉴开，天光云影共徘徊。\n问渠那得清如许？为有源头活水来。',
    '鉴：镜子。渠：它，指方塘。如许：这样。',
    '半亩见方的方塘像镜子一样明净，天光云影在水面来回闪动。要问它为何这样清澈？因为有源源不断的活水从源头流来。'),
  new SeedPoem('西江月·夜行黄沙道中', '辛弃疾', '宋', '明月别枝惊鹊，清风半夜鸣蝉。\n稻花香里说丰年，听取蛙声一片。',
    '别枝：斜伸的树枝。',
    '明亮的月光惊飞了枝头的喜鹊，清凉的夜风里传来阵阵蝉鸣。在稻花的香气里人们谈论着丰年，耳边传来一片蛙声。')
];

export class InitDataService {
  static async ensureInit(context: common.Context): Promise<void> {
    const inited: boolean = await PreferencesUtil.getInstance().getBoolean(Constant.STORAGE_FIRST_INIT, false);
    if (inited) {
      Logger.info(TAG, 'seed already initialized, skip');
      return;
    }
    const helper: DatabaseHelper = DatabaseHelper.getInstance();
    await helper.init(context);
    const store: relationalStore.RdbStore | null = helper.getStore();
    if (store === null) {
      return;
    }
    const count: number = await InitDataService.countPoems(store);
    if (count > 0) {
      await PreferencesUtil.getInstance().putBoolean(Constant.STORAGE_FIRST_INIT, true);
      return;
    }
    await helper.runInTransaction(async () => {
      const now: number = Date.now();
      for (const s of SEEDS) {
        const values: relationalStore.ValuesBucket = {
          'title': s.title,
          'author': s.author,
          'dynasty': s.dynasty,
          'content': s.content,
          'notes': s.notes,
          'translation': s.translation,
          'created_at': now
        };
        await store!!.insert(Constant.TABLE_POEM, values, relationalStore.ConflictResolution.ON_CONFLICT_REPLACE);
      }
    });
    await PreferencesUtil.getInstance().putBoolean(Constant.STORAGE_FIRST_INIT, true);
    Logger.info(TAG, `seed inserted: ${SEEDS.length} poems`);
  }

  private static async countPoems(store: relationalStore.RdbStore): Promise<number> {
    const rs: relationalStore.ResultSet = await store.querySql('SELECT COUNT(*) AS c FROM poem');
    let n: number = 0;
    if (rs.goToFirstRow()) {
      n = rs.getLong(rs.getColumnIndex('c'));
    }
    rs.close();
    return n;
  }
}
