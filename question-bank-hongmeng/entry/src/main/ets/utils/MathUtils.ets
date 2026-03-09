// 数学工具类 - 替代 mathjs 在 ArkTS 中的使用
export class MathUtils {
  
  // 大数类
  static bignumber(value: string | number): BigNumber {
    return new BigNumber(value.toString());
  }
  
  // 绝对值计算
  static abs(value: BigNumber | number | string): BigNumber {
    if (value instanceof BigNumber) {
      return value.abs();
    }
    return new BigNumber(value.toString()).abs();
  }
  
  // 加法运算
  static add(a: BigNumber | number | string, b: BigNumber | number | string): BigNumber {
    const numA = a instanceof BigNumber ? a : new BigNumber(a.toString());
    const numB = b instanceof BigNumber ? b : new BigNumber(b.toString());
    return numA.add(numB);
  }
  
  // 减法运算
  static subtract(a: BigNumber | number | string, b: BigNumber | number | string): BigNumber {
    const numA = a instanceof BigNumber ? a : new BigNumber(a.toString());
    const numB = b instanceof BigNumber ? b : new BigNumber(b.toString());
    return numA.subtract(numB);
  }
  
  // 乘法运算
  static multiply(a: BigNumber | number | string, b: BigNumber | number | string): BigNumber {
    const numA = a instanceof BigNumber ? a : new BigNumber(a.toString());
    const numB = b instanceof BigNumber ? b : new BigNumber(b.toString());
    return numA.multiply(numB);
  }
  
  // 除法运算
  static divide(a: BigNumber | number | string, b: BigNumber | number | string): BigNumber {
    const numA = a instanceof BigNumber ? a : new BigNumber(a.toString());
    const numB = b instanceof BigNumber ? b : new BigNumber(b.toString());
    return numA.divide(numB);
  }
  
  // 平方根
  static sqrt(value: number): number {
    return Math.sqrt(value);
  }
  
  // 幂运算
  static pow(base: number, exponent: number): number {
    return Math.pow(base, exponent);
  }
}

// 大数类实现
export class BigNumber {
  private value: string;
  private isNegative: boolean;
  
  constructor(value: string) {
    if (value.startsWith('-')) {
      this.isNegative = true;
      this.value = value.substring(1);
    } else {
      this.isNegative = false;
      this.value = value;
    }
    
    // 移除前导零
    this.value = this.removeLeadingZeros(this.value);
  }
  
  // 移除前导零
  private removeLeadingZeros(str: string): string {
    let result = str.replace(/^0+/, '');
    return result === '' ? '0' : result;
  }
  
  // 绝对值
  abs(): BigNumber {
    const result = new BigNumber(this.value);
    result.isNegative = false;
    return result;
  }
  
  // 加法
  add(other: BigNumber): BigNumber {
    if (this.isNegative === other.isNegative) {
      // 同号相加
      const result = this.addStrings(this.value, other.value);
      const bigNum = new BigNumber(result);
      bigNum.isNegative = this.isNegative;
      return bigNum;
    } else {
      // 异号相减
      const comparison = this.compareAbs(other);
      if (comparison === 0) {
        return new BigNumber('0');
      } else if (comparison > 0) {
        const result = this.subtractStrings(this.value, other.value);
        const bigNum = new BigNumber(result);
        bigNum.isNegative = this.isNegative;
        return bigNum;
      } else {
        const result = this.subtractStrings(other.value, this.value);
        const bigNum = new BigNumber(result);
        bigNum.isNegative = other.isNegative;
        return bigNum;
      }
    }
  }
  
  // 减法
  subtract(other: BigNumber): BigNumber {
    const negatedOther = new BigNumber(other.value);
    negatedOther.isNegative = !other.isNegative;
    return this.add(negatedOther);
  }
  
  // 乘法
  multiply(other: BigNumber): BigNumber {
    const result = this.multiplyStrings(this.value, other.value);
    const bigNum = new BigNumber(result);
    bigNum.isNegative = this.isNegative !== other.isNegative;
    return bigNum;
  }
  
  // 除法（简单实现）
  divide(other: BigNumber): BigNumber {
    // 简单实现，实际应用中可能需要更复杂的算法
    const thisNum = parseFloat(this.toString());
    const otherNum = parseFloat(other.toString());
    const result = thisNum / otherNum;
    return new BigNumber(result.toString());
  }
  
  // 比较绝对值
  private compareAbs(other: BigNumber): number {
    if (this.value.length !== other.value.length) {
      return this.value.length - other.value.length;
    }
    return this.value.localeCompare(other.value);
  }
  
  // 字符串加法
  private addStrings(num1: string, num2: string): string {
    let result = '';
    let carry = 0;
    let i = num1.length - 1;
    let j = num2.length - 1;
    
    while (i >= 0 || j >= 0 || carry > 0) {
      const digit1 = i >= 0 ? parseInt(num1[i]) : 0;
      const digit2 = j >= 0 ? parseInt(num2[j]) : 0;
      const sum = digit1 + digit2 + carry;
      
      result = (sum % 10) + result;
      carry = Math.floor(sum / 10);
      
      i--;
      j--;
    }
    
    return result;
  }
  
  // 字符串减法
  private subtractStrings(num1: string, num2: string): string {
    let result = '';
    let borrow = 0;
    let i = num1.length - 1;
    let j = num2.length - 1;
    
    while (i >= 0) {
      const digit1 = parseInt(num1[i]) - borrow;
      const digit2 = j >= 0 ? parseInt(num2[j]) : 0;
      
      if (digit1 >= digit2) {
        result = (digit1 - digit2) + result;
        borrow = 0;
      } else {
        result = (digit1 + 10 - digit2) + result;
        borrow = 1;
      }
      
      i--;
      j--;
    }
    
    return this.removeLeadingZeros(result);
  }
  
  // 字符串乘法
  private multiplyStrings(num1: string, num2: string): string {
    const result: number[] = new Array<number>(num1.length + num2.length).fill(0);
    
    for (let i = num1.length - 1; i >= 0; i--) {
      for (let j = num2.length - 1; j >= 0; j--) {
        const mul = parseInt(num1[i]) * parseInt(num2[j]);
        const p1 = i + j;
        const p2 = i + j + 1;
        const sum = mul + result[p2];
        
        result[p2] = sum % 10;
        result[p1] += Math.floor(sum / 10);
      }
    }
    
    let str = result.join('');
    return this.removeLeadingZeros(str);
  }
  
  // 转换为字符串
  toString(): string {
    return this.isNegative && this.value !== '0' ? '-' + this.value : this.value;
  }
  
  // 转换为数值
  valueOf(): number {
    return parseFloat(this.toString());
  }
} 