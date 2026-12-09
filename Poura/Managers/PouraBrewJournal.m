#import "beanArchive.h"
#import "PouraBrewJournal.h"
#import "PouraBeanCellar.h"
#import "PouraGroundsVault.h"

@implementation PouraBrewJournal

+ (PouraBrewJournal *)sharedJournal {
    static PouraBrewJournal *pouraJournal;
    static dispatch_once_t pouraJournalOnce;
    dispatch_once(&pouraJournalOnce, ^{ pouraJournal = [[PouraBrewJournal alloc] init]; });
    return pouraJournal;
}

- (NSArray<BrewTry *> *)allBrewTriesSortedByRating:(BOOL)pouraSortsByRating {
    NSFetchRequest *pouraBrewRequest = [NSFetchRequest fetchRequestWithEntityName:@"BrewTry"];
    NSSortDescriptor *pouraPrimarySort = pouraSortsByRating ? [NSSortDescriptor sortDescriptorWithKey:@"rating" ascending:NO] : [NSSortDescriptor sortDescriptorWithKey:@"createdAt" ascending:NO];
    pouraBrewRequest.sortDescriptors = @[pouraPrimarySort, [NSSortDescriptor sortDescriptorWithKey:@"createdAt" ascending:NO]];
    NSError *pouraBrewError = nil;
    NSArray *pouraBrews = [[PouraGroundsVault sharedVault].brewDeskContext executeFetchRequest:pouraBrewRequest error:&pouraBrewError];
    return pouraBrews ?: @[];
}

- (NSArray<BrewTry *> *)brewTriesForBean:(CoffeeBean *)pouraBean {
    if (!pouraBean.beanId) { return @[]; }
    NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"BrewTry"];
    request.predicate = [NSPredicate predicateWithFormat:@"beanId == %@", pouraBean.beanId];
    request.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"createdAt" ascending:NO]];
    NSError *error = nil;
    NSArray *pouraBrews = [[PouraGroundsVault sharedVault].brewDeskContext executeFetchRequest:request error:&error];
    return pouraBrews ?: @[];
}

- (BrewTry *)latestBrewTry {
    return [self allBrewTriesSortedByRating:NO].firstObject;
}

- (BrewTry *)latestBrewTryForBean:(CoffeeBean *)pouraBean {
    return [self brewTriesForBean:pouraBean].firstObject;
}

- (BrewTry *)pouraBrewTryFromJournalWithId:(NSString *)pouraBrewId {
    NSFetchRequest *pouraBrewRequest = [NSFetchRequest fetchRequestWithEntityName:@"BrewTry"];
    pouraBrewRequest.fetchLimit = 1;
    pouraBrewRequest.predicate = [NSPredicate predicateWithFormat:@"brewId == %@", pouraBrewId];
    NSError *pouraBrewError = nil;
    return [[PouraGroundsVault sharedVault].brewDeskContext executeFetchRequest:pouraBrewRequest error:&pouraBrewError].firstObject;
}

- (BrewTry *)bestCupForBean:(CoffeeBean *)pouraBean {
    for (BrewTry *pouraBrew in [self brewTriesForBean:pouraBean]) {
        if (pouraBrew.isFavorite.boolValue) { return pouraBrew; }
    }
    return nil;
}

- (BrewTry *)beginBrewTryDraft {
    NSManagedObjectContext *context = [PouraGroundsVault sharedVault].brewDeskContext;
    BrewTry *pouraBrew = [NSEntityDescription insertNewObjectForEntityForName:@"BrewTry" inManagedObjectContext:context];
    NSDate *now = [NSDate date];
    pouraBrew.brewId = NSUUID.UUID.UUIDString;
    pouraBrew.createdAt = now;
    pouraBrew.updatedAt = now;
    pouraBrew.method = @"V60";
    pouraBrew.rating = @0;
    pouraBrew.acidity = @0;
    pouraBrew.sweetness = @0;
    pouraBrew.bitterness = @0;
    pouraBrew.body = @0;
    pouraBrew.clarity = @0;
    pouraBrew.finish = @0;
    pouraBrew.isFavorite = @NO;
    return pouraBrew;
}

- (void)sealBrewTry:(BrewTry *)pouraBrew {
    pouraBrew.updatedAt = [NSDate date];
    if (pouraBrew.coffeeDose.doubleValue > 0 && pouraBrew.waterAmount.doubleValue > 0) {
        pouraBrew.ratio = [NSDecimalNumber decimalNumberWithString:[NSString stringWithFormat:@"%.2f", pouraBrew.waterAmount.doubleValue / pouraBrew.coffeeDose.doubleValue]];
    }
    [[PouraGroundsVault sharedVault] sealBrewLedger];
}

- (void)discardBrewTry:(BrewTry *)pouraBrew {
    [[PouraGroundsVault sharedVault].brewDeskContext deleteObject:pouraBrew];
    [[PouraGroundsVault sharedVault] sealBrewLedger];
}

- (void)toggleBestCupForBrewTry:(BrewTry *)pouraBrew {
    BOOL shouldMark = !pouraBrew.isFavorite.boolValue;
    if (shouldMark && pouraBrew.beanId.length) {
        NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"BrewTry"];
        request.predicate = [NSPredicate predicateWithFormat:@"beanId == %@", pouraBrew.beanId];
        NSArray<BrewTry *> *sameBeanBrews = [[PouraGroundsVault sharedVault].brewDeskContext executeFetchRequest:request error:nil] ?: @[];
        for (BrewTry *item in sameBeanBrews) {
            item.isFavorite = @NO;
        }
    }
    pouraBrew.isFavorite = @(shouldMark);
    pouraBrew.updatedAt = [NSDate date];
    [[PouraGroundsVault sharedVault] sealBrewLedger];
}

- (void)sweepPreviewCupsIfNeeded {
    NSArray<NSString *> *brewIds = @[
        @"POURA_SAMPLE_BREW_ETHIOPIA_V60",
        @"POURA_SAMPLE_BREW_COLOMBIA_ORIGAMI",
        @"POURA_SNAPSHOT_BREW_KENYA_V60",
        @"POURA_SNAPSHOT_BREW_COLOMBIA_ORIGAMI",
        @"POURA_SNAPSHOT_BREW_ETHIOPIA_KALITA",
        @"POURA_SNAPSHOT_BREW_GUATEMALA_CHEMEX"
    ];
    NSArray<NSString *> *beanIds = @[
        @"POURA_SAMPLE_BEAN_ETHIOPIA",
        @"POURA_SAMPLE_BEAN_COLOMBIA",
        @"POURA_SNAPSHOT_BEAN_KENYA",
        @"POURA_SNAPSHOT_BEAN_COLOMBIA",
        @"POURA_SNAPSHOT_BEAN_ETHIOPIA",
        @"POURA_SNAPSHOT_BEAN_GUATEMALA"
    ];
    NSManagedObjectContext *context = [PouraGroundsVault sharedVault].brewDeskContext;

    BOOL removed = NO;
    NSFetchRequest *brewRequest = [NSFetchRequest fetchRequestWithEntityName:@"BrewTry"];
    brewRequest.predicate = [NSPredicate predicateWithFormat:@"brewId IN %@ OR beanId IN %@", brewIds, beanIds];
    NSArray<BrewTry *> *pouraBrews = [context executeFetchRequest:brewRequest error:nil] ?: @[];
    for (BrewTry *pouraBrew in pouraBrews) {
        [context deleteObject:pouraBrew];
        removed = YES;
    }

    NSFetchRequest *beanRequest = [NSFetchRequest fetchRequestWithEntityName:@"CoffeeBean"];
    beanRequest.predicate = [NSPredicate predicateWithFormat:@"beanId IN %@", beanIds];
    NSArray<CoffeeBean *> *pouraBeans = [context executeFetchRequest:beanRequest error:nil] ?: @[];
    for (CoffeeBean *pouraBean in pouraBeans) {
        [context deleteObject:pouraBean];
        removed = YES;
    }

    if (removed) {
        [[PouraGroundsVault sharedVault] sealBrewLedger];
    }
}

- (void)clearPouraLocalJournal {
    NSManagedObjectContext *context = [PouraGroundsVault sharedVault].brewDeskContext;
    for (NSString *entityName in @[@"BrewTry", @"CoffeeBean"]) {
        NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:entityName];
        NSArray<NSManagedObject *> *objects = [context executeFetchRequest:request error:nil] ?: @[];
        for (NSManagedObject *object in objects) {
            [context deleteObject:object];
        }
    }
    [[PouraGroundsVault sharedVault] sealBrewLedger];
    if (!context.hasChanges) [[beanArchive dripTray] pulpSeparator:nil];
}

@end
