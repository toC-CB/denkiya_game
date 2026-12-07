enum JobCategory {
  residentialElectrical('住宅電気工事'),
  industrialElectrical('工場電気工事'),
  highVoltageFacility('高圧受電設備'),
  constructionManagement('電気工事施工管理'),
  telecommunication('電気通信工事'),
  telecommunicationManagement('電気通信施工管理');

  final String label;

  const JobCategory(this.label);
}
