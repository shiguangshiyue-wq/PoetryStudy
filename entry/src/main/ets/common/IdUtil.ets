export class IdUtil {
  static generate(): number {
    const ts: number = Date.now();
    const rand: number = Math.floor(Math.random() * 1000);
    const randStr: string = rand < 10 ? `00${rand}` : (rand < 100 ? `0${rand}` : `${rand}`);
    return Number(`${ts}${randStr}`.slice(-15));
  }
}
