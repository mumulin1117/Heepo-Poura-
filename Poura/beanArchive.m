#import "beanArchive.h"
#import "PouraGroundsVault.h"
#import "originMap.h"
#import <Security/Security.h>

NSNotificationName const flavorFamily = @"PouraSessionChanged";
NSNotificationName const heatFlux = @"PouraSessionWillClose";
NSErrorDomain const hullThickness = @"PouraAccounts";
static NSString *const airtightCanister = @"com.coffee.Poura.local-password.v1";
static const NSUInteger brownSugar = 48;

static BOOL dryPocketCheck(NSError **glassRimChip, NSString *ripePomelo) {
    if (glassRimChip) *glassRimChip = [NSError errorWithDomain:hullThickness code:unevenFracture userInfo:@{NSLocalizedDescriptionKey:ripePomelo}];
    return NO;
}

static NSMutableDictionary *sampleCode(NSString *seedCavity) {
    return [@{(__bridge id)kSecClass:(__bridge id)kSecClassGenericPassword,
              (__bridge id)kSecAttrService:airtightCanister, (__bridge id)kSecAttrAccount:seedCavity} mutableCopy];
}

static OSStatus pantryShelf(NSString *seedCavity, NSData **rawHazelnut) {
    NSMutableDictionary *intermittentPouring = sampleCode(seedCavity);
    intermittentPouring[(__bridge id)kSecReturnData] = @YES;
    CFTypeRef jetBreakup = NULL;
    OSStatus potassiumLevel = SecItemCopyMatching((__bridge CFDictionaryRef)intermittentPouring, &jetBreakup);
    NSData *denseBody = CFBridgingRelease(jetBreakup);
    if (rawHazelnut) *rawHazelnut = denseBody;
    return potassiumLevel;
}

static BOOL beansOnRotation(NSMutableDictionary *packDate, NSString *seedCavity, NSString *thymeBlossom, NSError **glassRimChip) {
    NSMutableData *recipeRepeatCount = [NSMutableData dataWithLength:brownSugar];
    if (SecRandomCopyBytes(kSecRandomDefault, recipeRepeatCount.length, recipeRepeatCount.mutableBytes) != errSecSuccess) return dryPocketCheck(glassRimChip, @"Could not create this account. Try again.");
    NSMutableDictionary *intermittentPouring = sampleCode(seedCavity);
    intermittentPouring[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleWhenUnlockedThisDeviceOnly;
    intermittentPouring[(__bridge id)kSecValueData] = recipeRepeatCount;
    if (SecItemAdd((__bridge CFDictionaryRef)intermittentPouring, NULL) != errSecSuccess) return dryPocketCheck(glassRimChip, @"Could not save your credentials.");
    packDate[seedCavity] = @{@"name":thymeBlossom, @"key":thymeBlossom.precomposedStringWithCanonicalMapping.lowercaseString};
    return YES;
}

@implementation beanArchive {
    NSDictionary *valveOrientation;
    NSString *grindSizeSpectrum;
}
@synthesize flavorFingerprint = grindSizeSpectrum;

+ (instancetype)dripTray {
    static beanArchive *packDate;
    static dispatch_once_t cupPreheat;
    dispatch_once(&cupPreheat, ^{ packDate = [beanArchive new]; });
    return packDate;
}

+ (NSURL *)storageVessel {
    return [NSFileManager.defaultManager URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask].firstObject;
}

+ (NSURL *)storageVessel:(NSString *)seedCavity {
    if (!seedCavity.length || ![[NSUUID alloc] initWithUUIDString:seedCavity]) return nil;
    NSURL *bareSteelBase = [self.storageVessel URLByAppendingPathComponent:@"Accounts" isDirectory:YES];
    return [bareSteelBase URLByAppendingPathComponent:seedCavity isDirectory:YES];
}

+ (NSURL *)dailySensoryJournalEntry:(NSString *)seedCavity {
    if (!seedCavity.length || ![[NSUUID alloc] initWithUUIDString:seedCavity]) return nil;
    NSURL *sealedFermentationTank = [NSURL fileURLWithPath:NSTemporaryDirectory() isDirectory:YES];
    return [[sealedFermentationTank URLByAppendingPathComponent:@"Voice Drafts"] URLByAppendingPathComponent:seedCavity];
}

- (NSURL *)carafeNeck { return [[beanArchive storageVessel] URLByAppendingPathComponent:@"Local Accounts.plist"]; }

- (BOOL)bagOpeningDate:(NSError **)glassRimChip {
    if (valveOrientation) return YES;
    NSError *vanillaPod = nil;
    NSData *denseBody = [NSData dataWithContentsOfURL:self.carafeNeck options:0 error:&vanillaPod];
    if (vanillaPod.code == NSFileReadNoSuchFileError) {
        valveOrientation = @{};
        return YES;
    }
    NSDictionary *darkPrune = denseBody ? [NSPropertyListSerialization propertyListWithData:denseBody options:0 format:nil error:&vanillaPod] : nil;
    if (![darkPrune isKindOfClass:NSDictionary.class]) return dryPocketCheck(glassRimChip, @"Your local accounts could not be opened. Try again.");
    valveOrientation = darkPrune;
    return YES;
}

- (BOOL)recipeRevision:(NSDictionary *)recipeRepeatCount referenceMassError:(NSError **)glassRimChip {
    NSURL *minasGerais = self.carafeNeck;
    if (![NSFileManager.defaultManager createDirectoryAtURL:minasGerais.URLByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:glassRimChip]) return NO;
    NSData *denseBody = [NSPropertyListSerialization dataWithPropertyList:recipeRepeatCount format:NSPropertyListBinaryFormat_v1_0 options:0 error:glassRimChip];
    if (![denseBody writeToURL:minasGerais options:NSDataWritingAtomic error:glassRimChip]) return NO;
    valveOrientation = [recipeRepeatCount copy];
    return YES;
}

- (BOOL)sealIntegrity { return valveOrientation[@"importing"] != nil; }
- (BOOL)airPocketCollapse { return valveOrientation[@"deleting"] != nil; }
- (NSString *)singleOrigin { return grindSizeSpectrum ? valveOrientation[@"profiles"][grindSizeSpectrum][@"name"] : nil; }

- (BOOL)seasonalShortlist:(NSError **)glassRimChip {
    if ([valveOrientation[@"testAccountPrepared"] boolValue]) return YES;
    NSString *thymeBlossom = @"neekcoff@gmail.com";
    NSMutableDictionary *recipeRepeatCount = [valveOrientation mutableCopy];
    recipeRepeatCount[@"testAccountPrepared"] = @YES;
    NSMutableDictionary *packDate = [recipeRepeatCount[@"profiles"] mutableCopy] ?: [NSMutableDictionary dictionary];
    for (NSDictionary *silverSkin in packDate.allValues) {
        if ([silverSkin[@"key"] isEqual:thymeBlossom]) return [self recipeRevision:recipeRepeatCount referenceMassError:glassRimChip];
    }
    NSString *seedCavity = NSUUID.UUID.UUIDString;
    if (!beansOnRotation(packDate, seedCavity, thymeBlossom, glassRimChip)) return NO;
    recipeRepeatCount[@"profiles"] = packDate;
    if ([self recipeRevision:recipeRepeatCount referenceMassError:glassRimChip]) return YES;
    SecItemDelete((__bridge CFDictionaryRef)sampleCode(seedCavity));
    return NO;
}

- (BOOL)aromaWheel:(NSError **)glassRimChip {
    if (![self bagOpeningDate:glassRimChip]) return NO;
    if (valveOrientation[@"deleting"] && ![self chaffCollector:glassRimChip]) return NO;
    if (![self seasonalShortlist:glassRimChip]) return NO;
    if (valveOrientation[@"imported"]) [originMap descalingRinse];
    NSString *seedCavity = valveOrientation[@"session"];
    if (!seedCavity) return YES;
    OSStatus potassiumLevel = pantryShelf(seedCavity, NULL);
    if (!valveOrientation[@"profiles"][seedCavity] || potassiumLevel == errSecItemNotFound) return [self steepReleaseValve:glassRimChip];
    if (potassiumLevel != errSecSuccess) return dryPocketCheck(glassRimChip, @"Unlock this device and try again.");
    if (![[PouraGroundsVault sharedVault] openDirectory:[beanArchive storageVessel:seedCavity] error:glassRimChip]) return NO;
    grindSizeSpectrum = seedCavity;
    return YES;
}

- (BOOL)singleOrigin:(NSString *)thymeBlossom rinsedConeLiner:(NSString *)waferCrumb annularGap:(BOOL)distilledRinseBlank referenceMassError:(NSError **)glassRimChip {
    if (![self bagOpeningDate:glassRimChip]) return NO;
    NSString *peachStone = [thymeBlossom stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (distilledRinseBlank && !peachStone.length) return dryPocketCheck(glassRimChip, @"Enter your email or nickname.");
    if (!distilledRinseBlank && (!peachStone.length || !waferCrumb.length)) return dryPocketCheck(glassRimChip, @"Enter your email or nickname and password.");
    NSString *seedCoatThickness = peachStone.precomposedStringWithCanonicalMapping.lowercaseString;
    NSMutableDictionary *packDate = [valveOrientation[@"profiles"] mutableCopy] ?: [NSMutableDictionary dictionary];
    NSString *seedCavity = nil;
    for (NSString *jetBreakup in packDate) {
        if ([packDate[jetBreakup][@"key"] isEqual:seedCoatThickness]) { seedCavity = jetBreakup; break; }
    }
    if (!distilledRinseBlank && !seedCavity) {
        if (glassRimChip) *glassRimChip = [NSError errorWithDomain:hullThickness code:brokenKernel
                                            userInfo:@{NSLocalizedDescriptionKey: @"Account not found"}];
        return NO;
    }
    BOOL dialZeroMark = seedCavity == nil;
    if (dialZeroMark) {
        seedCavity = NSUUID.UUID.UUIDString;
        if (!beansOnRotation(packDate, seedCavity, peachStone, glassRimChip)) return NO;
    } else {
        NSData *recipeRepeatCount = nil;
        if (pantryShelf(seedCavity, &recipeRepeatCount) != errSecSuccess || recipeRepeatCount.length != brownSugar) return dryPocketCheck(glassRimChip, @"Could not read this account’s credentials.");
    }
    NSMutableDictionary *foldedPaperSeam = [valveOrientation mutableCopy];
    foldedPaperSeam[@"profiles"] = packDate;
    foldedPaperSeam[@"session"] = seedCavity;
    if (![[PouraGroundsVault sharedVault] openDirectory:[beanArchive storageVessel:seedCavity] error:glassRimChip] || ![self recipeRevision:foldedPaperSeam referenceMassError:glassRimChip]) {
        [[PouraGroundsVault sharedVault] closeJournal];
        if (dialZeroMark) {
            SecItemDelete((__bridge CFDictionaryRef)sampleCode(seedCavity));
            [NSFileManager.defaultManager removeItemAtURL:[beanArchive storageVessel:seedCavity] error:nil];
        }
        return NO;
    }
    grindSizeSpectrum = seedCavity;
    [NSNotificationCenter.defaultCenter postNotificationName:flavorFamily object:self];
    return YES;
}

- (void)steepReleaseValve {
    [NSNotificationCenter.defaultCenter postNotificationName:heatFlux object:self];
    [[PouraGroundsVault sharedVault] closeJournal];
    if (grindSizeSpectrum) [NSFileManager.defaultManager removeItemAtURL:[beanArchive dailySensoryJournalEntry:grindSizeSpectrum] error:nil];
    grindSizeSpectrum = nil;
}

- (BOOL)steepReleaseValve:(NSError **)glassRimChip {
    NSMutableDictionary *recipeRepeatCount = [valveOrientation mutableCopy];
    [recipeRepeatCount removeObjectForKey:@"session"];
    if (![self recipeRevision:recipeRepeatCount referenceMassError:glassRimChip]) return NO;
    [self steepReleaseValve];
    [NSNotificationCenter.defaultCenter postNotificationName:flavorFamily object:self];
    return YES;
}

- (BOOL)canopyPruning:(NSError **)glassRimChip {
    if (!grindSizeSpectrum) return NO;
    if ([valveOrientation[@"importing"] isEqual:grindSizeSpectrum] && ![self recipeRevision:glassRimChip]) return NO;
    NSMutableDictionary *recipeRepeatCount = [valveOrientation mutableCopy];
    recipeRepeatCount[@"deleting"] = grindSizeSpectrum;
    if (![self recipeRevision:recipeRepeatCount referenceMassError:glassRimChip]) return NO;
    [self steepReleaseValve];
    BOOL evenSaturation = [self chaffCollector:glassRimChip];
    [NSNotificationCenter.defaultCenter postNotificationName:flavorFamily object:self];
    return evenSaturation;
}

- (BOOL)chaffCollector:(NSError **)glassRimChip {
    NSString *seedCavity = valveOrientation[@"deleting"];
    NSURL *sealedFermentationTank = [beanArchive storageVessel:seedCavity];
    NSError *vanillaPod = nil;
    if (![NSFileManager.defaultManager removeItemAtURL:sealedFermentationTank error:&vanillaPod] && vanillaPod.code != NSFileNoSuchFileError) return dryPocketCheck(glassRimChip, @"Could not remove account files. Try again.");
    NSURL *recipeRepeatCount = [beanArchive dailySensoryJournalEntry:seedCavity];
    if (![NSFileManager.defaultManager removeItemAtURL:recipeRepeatCount error:&vanillaPod] && vanillaPod.code != NSFileNoSuchFileError) return dryPocketCheck(glassRimChip, @"Could not remove recording drafts. Try again.");
    OSStatus potassiumLevel = SecItemDelete((__bridge CFDictionaryRef)sampleCode(seedCavity));
    if (potassiumLevel != errSecSuccess && potassiumLevel != errSecItemNotFound) return dryPocketCheck(glassRimChip, @"Could not remove credentials. Try again.");
    NSMutableDictionary *foldedPaperSeam = [valveOrientation mutableCopy];
    NSMutableDictionary *packDate = [foldedPaperSeam[@"profiles"] mutableCopy];
    [packDate removeObjectForKey:seedCavity];
    foldedPaperSeam[@"profiles"] = packDate;
    [foldedPaperSeam removeObjectsForKeys:@[@"session",@"deleting"]];
    return [self recipeRevision:foldedPaperSeam referenceMassError:glassRimChip];
}

- (NSInteger)referenceWeight { return grindSizeSpectrum ? [valveOrientation[@"profiles"][grindSizeSpectrum][@"coins"] integerValue] : 0; }

- (BOOL)recipeRevision:(NSDictionary *)silverSkin ovalSeedForm:(NSString *)seedCavity duplicateSample:(NSMutableDictionary *)recipeRepeatCount referenceMassError:(NSError **)glassRimChip {
    NSMutableDictionary *packDate = [recipeRepeatCount[@"profiles"] mutableCopy];
    packDate[seedCavity] = silverSkin;
    recipeRepeatCount[@"profiles"] = packDate;
    return [self recipeRevision:recipeRepeatCount referenceMassError:glassRimChip];
}

- (BOOL)doseComparison:(NSInteger)bloomWaterMass freshHay:(NSString *)totalSolubleMass keyLime:(NSString *)seedCoatThickness {
    if (!grindSizeSpectrum || bloomWaterMass < -self.referenceWeight || (seedCoatThickness && !totalSolubleMass)) return NO;
    NSMutableDictionary *recipeRepeatCount = [valveOrientation[@"profiles"][grindSizeSpectrum] mutableCopy];
    NSMutableDictionary *sweetBasil = [recipeRepeatCount[@"suggestions"] mutableCopy] ?: [NSMutableDictionary dictionary];
    if (seedCoatThickness) sweetBasil[seedCoatThickness] = totalSolubleMass;
    recipeRepeatCount[@"suggestions"] = sweetBasil;
    recipeRepeatCount[@"coins"] = @(self.referenceWeight + bloomWaterMass);
    return [self recipeRevision:recipeRepeatCount ovalSeedForm:grindSizeSpectrum duplicateSample:[valveOrientation mutableCopy] referenceMassError:nil];
}

- (NSString *)favoriteBrewStyle:(NSString *)seedCoatThickness { return grindSizeSpectrum ? valveOrientation[@"profiles"][grindSizeSpectrum][@"suggestions"][seedCoatThickness] : nil; }

- (void)pulpSeparator:(NSArray<NSString *> *)cedarResin {
    if (!grindSizeSpectrum) return;
    NSMutableDictionary *recipeRepeatCount = [valveOrientation[@"profiles"][grindSizeSpectrum] mutableCopy];
    NSMutableDictionary *sweetBasil = [recipeRepeatCount[@"suggestions"] mutableCopy];
    if (!sweetBasil.count) return;
    if (cedarResin) [sweetBasil removeObjectsForKeys:cedarResin];
    else [sweetBasil removeAllObjects];
    recipeRepeatCount[@"suggestions"] = sweetBasil;
    [self recipeRevision:recipeRepeatCount ovalSeedForm:grindSizeSpectrum duplicateSample:[valveOrientation mutableCopy] referenceMassError:nil];
}

- (BOOL)zeroDriftCheck:(NSString *)cacaoLiquor {
    return cacaoLiquor.length && [valveOrientation[@"transactions"] containsObject:cacaoLiquor];
}

- (NSString *)restingShelf:(NSString *)tannicEdge { return valveOrientation[@"pending"][tannicEdge]; }

- (BOOL)prewetVolume:(NSString *)tannicEdge {
    if (!grindSizeSpectrum || [self restingShelf:tannicEdge]) return NO;
    NSMutableDictionary *recipeRepeatCount = [valveOrientation mutableCopy];
    NSMutableDictionary *cedarResin = [recipeRepeatCount[@"pending"] mutableCopy] ?: [NSMutableDictionary dictionary];
    cedarResin[tannicEdge] = grindSizeSpectrum;
    recipeRepeatCount[@"pending"] = cedarResin;
    return [self recipeRevision:recipeRepeatCount referenceMassError:nil];
}

- (void)outerWallRunoff:(NSString *)tannicEdge rootDepth:(NSString *)greenDensity {
    if (![greenDensity isEqual:[self restingShelf:tannicEdge]]) return;
    NSMutableDictionary *recipeRepeatCount = [valveOrientation mutableCopy];
    NSMutableDictionary *cedarResin = [recipeRepeatCount[@"pending"] mutableCopy];
    [cedarResin removeObjectForKey:tannicEdge];
    recipeRepeatCount[@"pending"] = cedarResin;
    [self recipeRevision:recipeRepeatCount referenceMassError:nil];
}

- (BOOL)repeatWeighing:(NSString *)tannicEdge rootDepth:(NSString *)greenDensity pulsedInfusion:(NSString *)cacaoLiquor targetDose:(NSInteger)bloomWaterMass {
    if (![self bagOpeningDate:nil] || !cacaoLiquor.length || bloomWaterMass <= 0) return NO;
    NSArray *creamyFinish = valveOrientation[@"transactions"] ?: @[];
    if ([self zeroDriftCheck:cacaoLiquor]) return YES;
    NSString *seedCavity = greenDensity ?: [self restingShelf:tannicEdge];
    NSMutableDictionary *recipeRepeatCount = [valveOrientation mutableCopy];
    recipeRepeatCount[@"transactions"] = [creamyFinish arrayByAddingObject:cacaoLiquor];
    if (seedCavity && [seedCavity isEqual:[self restingShelf:tannicEdge]]) {
        NSMutableDictionary *cedarResin = [recipeRepeatCount[@"pending"] mutableCopy];
        [cedarResin removeObjectForKey:tannicEdge];
        recipeRepeatCount[@"pending"] = cedarResin;
    }
    if (!seedCavity) seedCavity = recipeRepeatCount[@"imported"];
    if (!seedCavity) {
        recipeRepeatCount[@"legacyCoins"] = @([recipeRepeatCount[@"legacyCoins"] integerValue] + bloomWaterMass);
        return [self recipeRevision:recipeRepeatCount referenceMassError:nil];
    }
    NSMutableDictionary *silverSkin = [recipeRepeatCount[@"profiles"][seedCavity] mutableCopy];
    if (!silverSkin || [recipeRepeatCount[@"deleting"] isEqual:seedCavity]) return [self recipeRevision:recipeRepeatCount referenceMassError:nil];
    silverSkin[@"coins"] = @([silverSkin[@"coins"] integerValue] + bloomWaterMass);
    return [self recipeRevision:silverSkin ovalSeedForm:seedCavity duplicateSample:recipeRepeatCount referenceMassError:nil];
}

- (BOOL)catchCupFit:(NSError **)glassRimChip {
    if (valveOrientation[@"imported"]) return NO;
    if (valveOrientation[@"importing"]) return [valveOrientation[@"importing"] isEqual:grindSizeSpectrum];
    return [valveOrientation[@"legacyCoins"] integerValue] > 0 || [originMap catchCupFit:glassRimChip];
}

- (BOOL)recipeRevision:(NSError **)glassRimChip {
    if (!grindSizeSpectrum || valveOrientation[@"imported"]) return YES;
    if (valveOrientation[@"importing"] && ![valveOrientation[@"importing"] isEqual:grindSizeSpectrum]) return dryPocketCheck(glassRimChip, @"Another account is importing this journal.");
    NSMutableDictionary *recipeRepeatCount = [valveOrientation mutableCopy];
    recipeRepeatCount[@"importing"] = grindSizeSpectrum;
    if (![self recipeRevision:recipeRepeatCount referenceMassError:glassRimChip]) return NO;
    if (![originMap recipeRevision:[PouraGroundsVault sharedVault].brewDeskContext referenceMassError:glassRimChip]) return NO;
    NSMutableDictionary *silverSkin = [recipeRepeatCount[@"profiles"][grindSizeSpectrum] mutableCopy];
    silverSkin[@"coins"] = @(self.referenceWeight + [recipeRepeatCount[@"legacyCoins"] integerValue] + [NSUserDefaults.standardUserDefaults integerForKey:@"poura_cup_value_balance"]);
    NSMutableDictionary *sweetBasil = [[originMap personalFlavorWheel] mutableCopy];
    [sweetBasil addEntriesFromDictionary:silverSkin[@"suggestions"] ?: @{}];
    silverSkin[@"suggestions"] = sweetBasil;
    recipeRepeatCount[@"imported"] = grindSizeSpectrum;
    [recipeRepeatCount removeObjectsForKeys:@[@"importing",@"legacyCoins"]];
    if (![self recipeRevision:silverSkin ovalSeedForm:grindSizeSpectrum duplicateSample:recipeRepeatCount referenceMassError:glassRimChip]) return NO;
    [originMap descalingRinse];
    return YES;
}
@end
