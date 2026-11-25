import { hilog } from '@kit.PerformanceAnalysisKit';
import { Constant } from './Constant';

export class Logger {
  private static readonly domain: number = Constant.LOG_DOMAIN;
  private static readonly tag: string = Constant.LOG_TAG;

  static debug(tag: string, msg: string): void {
    hilog.debug(Logger.domain, Logger.tag, '[%s] %s', tag, msg);
  }

  static info(tag: string, msg: string): void {
    hilog.info(Logger.domain, Logger.tag, '[%s] %s', tag, msg);
  }

  static warn(tag: string, msg: string): void {
    hilog.warn(Logger.domain, Logger.tag, '[%s] %s', tag, msg);
  }

  static error(tag: string, msg: string): void {
    hilog.error(Logger.domain, Logger.tag, '[%s] %s', tag, msg);
  }
}
