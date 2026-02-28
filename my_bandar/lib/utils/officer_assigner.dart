import 'dart:math';

class OfficerAssigner {
  static final Map<String, List<String>> _authorityOfficers = {
    "DBKL": [
      "Encik Amir (DBKL)",
      "Pn. Farah (DBKL)",
      "Mr. Kelvin (DBKL)",
    ],
    "MBSA": [
      "Encik Hakim (MBSA)",
      "Pn. Aisyah (MBSA)",
    ],
    "MBPJ": [
      "Mr. Daniel (MBPJ)",
      "Pn. Mei Ling (MBPJ)",
    ],
    "MBSJ": [
      "Encik Faiz (MBSJ)",
      "Pn. Nurul (MBSJ)",
    ],
    "MPK": [
      "Mr. Ravi (MPK)",
      "Pn. Siti (MPK)",
    ],
    "MPAJ": [
      "Encik Zaki (MPAJ)",
      "Pn. Alina (MPAJ)",
    ],
    "MPKj": [
      "Mr. Johan (MPKj)",
      "Pn. Hani (MPKj)",
    ],
    "MPSepang": [
      "Encik Rizal (MPSepang)",
      "Pn. Sofia (MPSepang)",
    ],
    "MPHS": [
      "Mr. Azlan (MPHS)",
      "Pn. Jasmine (MPHS)",
    ],
    "MDKL": [
      "Encik Kamal (MDKL)",
      "Pn. Suraya (MDKL)",
    ],
    "MDSB": [
      "Mr. Hafiz (MDSB)",
      "Pn. Aina (MDSB)",
    ],
  };

  static final Random _random = Random();

  static String assignOfficer(String authority) {
    final officers = _authorityOfficers[authority];

    if (officers == null || officers.isEmpty) {
      return "Unassigned";
    }

    return officers[_random.nextInt(officers.length)];
  }
}