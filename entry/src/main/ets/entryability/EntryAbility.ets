import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { DatabaseHelper } from '../model/DatabaseHelper';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { InitDataService } from '../service/InitDataService';
import { Constant } from '../common/Constant';
import { Logger } from '../common/Logger';

const TAG: string = 'EntryAbility';

export default class EntryAbility extends UIAbility {
  private initPromise: Promise<void> | null = null;

  private async initAll(context: common.Context): Promise<void> {
    await PreferencesUtil.getInstance().init(context);
    await DatabaseHelper.getInstance().init(context);
    await InitDataService.ensureInit(context);
    const dark: boolean = await PreferencesUtil.getInstance()
      .getBoolean(Constant.STORAGE_DARK_MODE, false);
    AppStorage.setOrCreate<boolean>(Constant.STORAGE_DARK_MODE, dark);
    Logger.info(TAG, 'all services initialized');
  }

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    Logger.info(TAG, 'onCreate');
    const ctx: common.Context = this.context;
    this.initPromise = this.initAll(ctx).catch((e: Error) => {
      Logger.error(TAG, `init failed: ${e.message}`);
    });
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    Logger.info(TAG, 'onWindowStageCreate');
    this.loadUi(windowStage);
  }

  // 先等初始化完成再 loadContent，避免首屏在建表 / 播种完成前发起查询
  private async loadUi(windowStage: window.WindowStage): Promise<void> {
    if (this.initPromise !== null) {
      await this.initPromise;
    }
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        Logger.error(TAG, `loadContent failed: ${JSON.stringify(err)}`);
        return;
      }
      Logger.info(TAG, 'Index loaded');
    });
  }

  onForeground(): void {
    Logger.info(TAG, 'onForeground');
  }

  onBackground(): void {
    Logger.info(TAG, 'onBackground');
  }

  onDestroy(): void {
    Logger.info(TAG, 'onDestroy');
  }
}
