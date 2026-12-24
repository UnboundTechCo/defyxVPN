/// The store products that top up the wallet balance.
const Set<String> balanceProductIds = {
  'de.unboundtech.defyxvpn.balance.1',
  'de.unboundtech.defyxvpn.balance.2',
  'de.unboundtech.defyxvpn.balance.3',
  'de.unboundtech.defyxvpn.balance.5',
  'de.unboundtech.defyxvpn.balance.10',
  'de.unboundtech.defyxvpn.balance.25',
  'de.unboundtech.defyxvpn.balance.50',
};

/// The key a purchase is processed under, so it is credited only once at a
/// time.
String purchaseKeyOf(String? purchaseId, String proof) => purchaseId ?? proof;
