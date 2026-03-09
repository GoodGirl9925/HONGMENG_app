/**
 * 考试类型
 */
export class ExamType {
  /**
   * 类型ID
   */
  id: string;
  
  /**
   * 类型名称
   */
  name: string;
  
  constructor(id: string, name: string) {
    this.id = id;
    this.name = name;
  }
}

/**
 * 地区范围
 */
export class RegionRange {
  /**
   * 地区ID
   */
  id: string;
  
  /**
   * 地区名称
   */
  name: string;
  
  constructor(id: string, name: string) {
    this.id = id;
    this.name = name;
  }
}

/**
 * 时间范围
 */
export class TimeRange {
  /**
   * 范围ID
   */
  id: string;
  
  /**
   * 范围名称
   */
  name: string;
  
  constructor(id: string, name: string) {
    this.id = id;
    this.name = name;
  }
}

/**
 * 地区范围数据
 */
const REGION_RANGES: RegionRange[] = [
  new RegionRange('all', '全部'),
  new RegionRange('beijing', '北京市'),
  new RegionRange('tianjin', '天津市'),
  new RegionRange('hebei', '河北省'),
  new RegionRange('shanxi', '山西省'),
  new RegionRange('neimenggu', '内蒙古自治区'),
  new RegionRange('liaoning', '辽宁省'),
  new RegionRange('jilin', '吉林省'),
  new RegionRange('heilongjiang', '黑龙江省'),
  new RegionRange('shanghai', '上海市'),
  new RegionRange('jiangsu', '江苏省'),
  new RegionRange('zhejiang', '浙江省'),
  new RegionRange('anhui', '安徽省'),
  new RegionRange('fujian', '福建省'),
  new RegionRange('jiangxi', '江西省'),
  new RegionRange('shandong', '山东省'),
  new RegionRange('henan', '河南省'),
  new RegionRange('hubei', '湖北省'),
  new RegionRange('hunan', '湖南省'),
  new RegionRange('guangdong', '广东省'),
  new RegionRange('guangxi', '广西壮族自治区'),
  new RegionRange('hainan', '海南省'),
  new RegionRange('chongqing', '重庆市'),
  new RegionRange('sichuan', '四川省'),
  new RegionRange('guizhou', '贵州省'),
  new RegionRange('yunnan', '云南省'),
  new RegionRange('xizang', '西藏自治区'),
  new RegionRange('shaanxi', '陕西省'),
  new RegionRange('gansu', '甘肃省'),
  new RegionRange('qinghai', '青海省'),
  new RegionRange('ningxia', '宁夏回族自治区'),
  new RegionRange('xinjiang', '新疆维吾尔自治区'),
  new RegionRange('hongkong', '香港特别行政区'),
  new RegionRange('macao', '澳门特别行政区'),
  new RegionRange('taiwan', '台湾省')
];

/**
 * 时间范围数据
 */
const TIME_RANGES: TimeRange[] = [
  new TimeRange('all', '全部'),
  new TimeRange('recent1', '近1年'),
  new TimeRange('recent3', '近3年'),
  new TimeRange('recent5', '近5年'),
  new TimeRange('recent10', '近10年'),
  new TimeRange('recent15', '近15年'),

];

/**
 * 考试类型服务
 */
export class ExamTypeService {
  /**
   * 获取地区范围列表
   */
  static getRegionRanges(): RegionRange[] {
    return REGION_RANGES;
  }
  
  /**
   * 获取时间范围列表
   */
  static getTimeRanges(): TimeRange[] {
    return TIME_RANGES;
  }
} 