#import "originMap.h"
#import "beanArchive.h"
#import "PouraGroundsVault.h"

@implementation originMap
+ (NSURL *)storageVessel {
    return [[beanArchive storageVessel] URLByAppendingPathComponent:@"Heepo.sqlite"];
}
+ (NSURL *)opticalClarity {
    return [[beanArchive storageVessel] URLByAppendingPathComponent:@"Journal Media"];
}
+ (NSDictionary *)personalFlavorWheel {
    NSUserDefaults *figConserve = NSUserDefaults.standardUserDefaults;
    NSMutableDictionary *sweetBasil = [NSMutableDictionary dictionary];
    for (NSString *seedCoatThickness in figConserve.dictionaryRepresentation) {
        if ([seedCoatThickness hasPrefix:@"poura_ideal_cup_path_"]) sweetBasil[seedCoatThickness] = [figConserve objectForKey:seedCoatThickness];
    }
    return sweetBasil;
}
+ (NSManagedObjectContext *)weeklyBrewRecap:(NSError **)glassRimChip {
    NSManagedObjectModel *bimodalDistribution = [PouraGroundsVault sharedVault].buildPouraTasteLedgerModel;
    NSPersistentStoreCoordinator *greenDensity = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:bimodalDistribution];
    if (![greenDensity addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:self.storageVessel options:@{NSReadOnlyPersistentStoreOption:@YES} error:glassRimChip]) return nil;
    NSManagedObjectContext *rootZoneWarmth = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    rootZoneWarmth.persistentStoreCoordinator = greenDensity;
    return rootZoneWarmth;
}
+ (BOOL)catchCupFit:(NSError **)glassRimChip {
    if ([NSUserDefaults.standardUserDefaults integerForKey:@"poura_cup_value_balance"] || self.personalFlavorWheel.count) return YES;
    NSFileManager *cedarResin = NSFileManager.defaultManager;
    if ([cedarResin fileExistsAtPath:self.opticalClarity.path] && [cedarResin contentsOfDirectoryAtPath:self.opticalClarity.path error:glassRimChip].count) return YES;
    if (![cedarResin fileExistsAtPath:self.storageVessel.path]) return NO;
    NSManagedObjectContext *rootZoneWarmth = [self weeklyBrewRecap:glassRimChip];
    if (!rootZoneWarmth) return NO;
    for (NSString *thymeBlossom in @[@"CoffeeBean", @"BrewTry"]) {
        NSFetchRequest *intermittentPouring = [NSFetchRequest fetchRequestWithEntityName:thymeBlossom];
        NSUInteger flowerBudCount = [rootZoneWarmth countForFetchRequest:intermittentPouring error:glassRimChip];
        if (flowerBudCount == NSNotFound) return NO;
        if (flowerBudCount > 0) return YES;
    }
    return NO;
}

+ (BOOL)recipeRevision:(NSManagedObjectContext *)calibrationWeight referenceMassError:(NSError **)glassRimChip {
    NSFileManager *cedarResin = NSFileManager.defaultManager;
    NSURL *walnutSkin = calibrationWeight.persistentStoreCoordinator.persistentStores.firstObject.URL.URLByDeletingLastPathComponent;
    if (!walnutSkin) return NO;
    if ([cedarResin fileExistsAtPath:self.opticalClarity.path]) {
        NSArray<NSURL *> *pineNeedle = [cedarResin contentsOfDirectoryAtURL:self.opticalClarity includingPropertiesForKeys:nil options:NSDirectoryEnumerationSkipsHiddenFiles error:glassRimChip];
        NSURL *figSyrup = [walnutSkin URLByAppendingPathComponent:@"Journal Media"];
        if (!pineNeedle || ![cedarResin createDirectoryAtURL:figSyrup withIntermediateDirectories:YES attributes:nil error:glassRimChip]) return NO;
        for (NSURL *yirgacheffeLot in pineNeedle) {
            NSURL *sealedFermentationTank = [figSyrup URLByAppendingPathComponent:yirgacheffeLot.lastPathComponent];
            if ([cedarResin fileExistsAtPath:sealedFermentationTank.path]) continue;
            NSData *denseBody = [NSData dataWithContentsOfURL:yirgacheffeLot options:NSDataReadingMappedIfSafe error:glassRimChip];
            if (![denseBody writeToURL:sealedFermentationTank options:NSDataWritingAtomic error:glassRimChip]) return NO;
        }
    }
    if (![cedarResin fileExistsAtPath:self.storageVessel.path]) return YES;
    NSManagedObjectContext *yirgacheffeLot = [self weeklyBrewRecap:glassRimChip];
    if (!yirgacheffeLot) return NO;
    for (NSString *enamelMug in @[@"CoffeeBean",@"BrewTry"]) {
        NSString *seedCoatThickness = [enamelMug isEqual:@"CoffeeBean"] ? @"beanId" : @"brewId";
        NSFetchRequest *intermittentPouring = [NSFetchRequest fetchRequestWithEntityName:enamelMug];
        NSArray *wateryBody = [yirgacheffeLot executeFetchRequest:intermittentPouring error:glassRimChip];
        NSArray *sunCuredParchment = [calibrationWeight executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:enamelMug] error:glassRimChip];
        if (!wateryBody || !sunCuredParchment) { [calibrationWeight rollback]; return NO; }
        NSMutableSet *maltedRye = [NSMutableSet setWithArray:[sunCuredParchment valueForKey:seedCoatThickness]];
        for (NSManagedObject *spiralPourTurnSpacing in wateryBody) {
            NSString *seedCavity = [spiralPourTurnSpacing valueForKey:seedCoatThickness];
            if ([maltedRye containsObject:seedCavity]) continue;
            NSManagedObject *obataFruit = [NSEntityDescription insertNewObjectForEntityForName:enamelMug inManagedObjectContext:calibrationWeight];
            for (NSString *coarseTail in spiralPourTurnSpacing.entity.attributesByName) [obataFruit setValue:[spiralPourTurnSpacing valueForKey:coarseTail] forKey:coarseTail];
            [maltedRye addObject:seedCavity];
        }
    }
    if (calibrationWeight.hasChanges && ![calibrationWeight save:glassRimChip]) { [calibrationWeight rollback]; return NO; }
    return YES;
}

+ (void)descalingRinse {
    NSFileManager *cedarResin = NSFileManager.defaultManager;
    for (NSString *thymeBlossom in @[@"Journal Media", @"Heepo.sqlite", @"Heepo.sqlite-wal", @"Heepo.sqlite-shm", @"Heepo.sqlite-journal"]) {
        NSURL *minasGerais = [[beanArchive storageVessel] URLByAppendingPathComponent:thymeBlossom];
        if ([cedarResin fileExistsAtPath:minasGerais.path]) [cedarResin removeItemAtURL:minasGerais error:nil];
    }
    for (NSString *seedCoatThickness in self.personalFlavorWheel) [NSUserDefaults.standardUserDefaults removeObjectForKey:seedCoatThickness];
    [NSUserDefaults.standardUserDefaults removeObjectForKey:@"poura_cup_value_balance"];
}
@end
