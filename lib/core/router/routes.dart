/// Centralized route paths + names.
abstract final class Routes {
  static const landing = '/';
  static const auth = '/auth';
  static const onboarding = '/onboarding';

  static const closet = '/closet';
  static const addItem = 'add'; // -> /closet/add
  static const itemDetail = 'item/:id'; // -> /closet/item/:id

  static const outfits = '/outfits';
  static const styleMe = 'style-me';
  static const explore = 'explore';
  static const shop = 'shop';
  static const wishlist = 'wishlist';

  static const tryOn = '/tryon';

  static const dna = '/dna';
  static const recap = 'recap';

  static const profile = '/profile';
  static const settings = 'settings';
  static const plan = 'plan';
  static const tripDetail = 'trip/:id'; // -> /profile/plan/trip/:id
  static const pack = 'trip/:id/pack';

  // Full paths for go() navigation.
  static String itemDetailPath(String id) => '$closet/item/$id';
  static const styleMePath = '$outfits/style-me';
  static const explorePath = '$outfits/explore';
  static const shopPath = '$outfits/shop';
  static const wishlistPath = '$outfits/wishlist';
  static const addItemPath = '$closet/add';
  static const recapPath = '$dna/recap';
  static const settingsPath = '$profile/settings';
  static const planPath = '$profile/plan';
  static String tripDetailPath(String id) => '$planPath/trip/$id';
  static String packPath(String id) => '$planPath/trip/$id/pack';
}
