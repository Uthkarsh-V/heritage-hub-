class IndiaRegions {
  IndiaRegions._();

  static const Map<String, List<String>> stateDistricts = {
    'Karnataka': [
      'Mysuru',
      'Bengaluru',
      'Mangaluru',
      'Udupi',
      'Hubballi-Dharwad',
      'Belagavi',
      'Hampi (Vijayanagara)',
      'Shivamogga',
      'Hassan',
      'Kodagu',
      'Chikkamagaluru',
      'Kalaburagi',
    ],
    'Tamil Nadu': ['Chennai', 'Madurai', 'Thanjavur', 'Kanchipuram', 'Coimbatore'],
    'Kerala': ['Kochi', 'Thiruvananthapuram', 'Thrissur', 'Kozhikode'],
    'Maharashtra': ['Mumbai', 'Pune', 'Kolhapur', 'Nashik', 'Aurangabad'],
    'Rajasthan': ['Jaipur', 'Udaipur', 'Jodhpur', 'Pushkar'],
    'Andhra Pradesh & Telangana': ['Hyderabad', 'Tirupati', 'Warangal', 'Vijayawada'],
  };

  static const Map<String, List<String>> districtTowns = {
    'Mysuru': ['Mysuru City', 'Nanjangud', 'Srirangapatna', 'Talakadu'],
    'Bengaluru': ['Bengaluru Central', 'Malleswaram', 'Basavanagudi', 'Jayanagar', 'Yelahanka'],
    'Mangaluru': ['Mangaluru City', 'Kudroli', 'Moodabidri', 'Dharmasthala'],
    'Udupi': ['Udupi Town', 'Manipal', 'Karkala', 'Kundapura'],
    'Hubballi-Dharwad': ['Hubballi', 'Dharwad', 'Kalghatgi'],
    'Belagavi': ['Belagavi City', 'Saundatti', 'Gokak', 'Kittur'],
    'Hampi (Vijayanagara)': ['Hampi Bazaar', 'Kamalapur', 'Anegundi', 'Hosapete'],
  };

  static const List<String> culturalInterests = [
    'Jathras & Festivals',
    'Temples & Architecture',
    'Folk Dance & Music',
    'Regional Food',
    'Handicrafts & Textiles',
    'Heritage Walks',
    'Photography',
    'Local Stories',
  ];

  static const List<String> reelCategories = [
    'Dance',
    'Music',
    'Food',
    'Temple',
    'Art',
    'Festival',
    'Story',
  ];
}
