import { promptAction } from '@kit.ArkUI';

export class ToastUtil {
  static show(message: string, duration: number = 1500): void {
    try {
      promptAction.showToast({ message: message, duration: duration });
    } catch (e) {
    }
  }

  static async confirm(title: string, message: string, confirmText: string): Promise<number> {
    try {
      const result: promptAction.ShowDialogSuccessResponse = await promptAction.showDialog({
        title: title,
        message: message,
        buttons: [
          { text: '取消', color: '#999999' },
          { text: confirmText, color: '#F44336' }
        ]
      });
      return result.index;
    } catch (e) {
      return -1;
    }
  }
}
