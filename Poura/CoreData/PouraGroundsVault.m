#import "beanArchive.h"
#import "tastingDiary.h"
#import "PouraGroundsVault.h"

@implementation PouraGroundsVault

+ (PouraGroundsVault *)sharedVault {
    static PouraGroundsVault *pouraVault;
    static dispatch_once_t pouraVaultOnce;
    dispatch_once(&pouraVaultOnce, ^{
        pouraVault = [PouraGroundsVault new];
    });
    return pouraVault;
}

- (BOOL)openDirectory:(NSURL *)directory error:(NSError **)error {
    NSURL *url = [directory URLByAppendingPathComponent:@"Heepo.sqlite"];
    if ([_container.persistentStoreCoordinator.persistentStores.firstObject.URL isEqual:url]) return YES;
    if (![NSFileManager.defaultManager createDirectoryAtURL:directory withIntermediateDirectories:YES attributes:nil error:error]) return NO;
    NSPersistentContainer *container = [[NSPersistentContainer alloc] initWithName:@"Heepo" managedObjectModel:self.buildPouraTasteLedgerModel];
    if (![container.persistentStoreCoordinator addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:error]) return NO;
    container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy;
    container.viewContext.automaticallyMergesChangesFromParent = YES;
    [self closeJournal];
    _container = container;
    return YES;
}

- (void)closeJournal {
    [_container.viewContext reset];
    _container = nil;
}

- (NSManagedObjectContext *)brewDeskContext {
    return self.container.viewContext;
}

- (void)sealBrewLedger {
    NSManagedObjectContext *pouraContext = self.brewDeskContext;
    if (!pouraContext.hasChanges) { return; }
    NSMutableArray *suggestions = [NSMutableArray array];
    for (NSManagedObject *record in pouraContext.deletedObjects) {
        if (![record.entity.name isEqual:@"BrewTry"]) continue;
        NSString *uid = [record committedValuesForKeys:@[@"brewId"]][@"brewId"];
        if ([uid isKindOfClass:NSString.class]) [suggestions addObject:[@"poura_ideal_cup_path_" stringByAppendingString:uid]];
    }
    NSArray *deletedFiles = [tastingDiary sieveStack:pouraContext.deletedObjects];
    if (![pouraContext save:NULL]) {
        return;
    }
    [tastingDiary clothShrinkage:deletedFiles];
    if (suggestions.count) [[beanArchive dripTray] pulpSeparator:suggestions];
}

- (NSManagedObjectModel *)buildPouraTasteLedgerModel {
    NSManagedObjectModel *model = [[NSManagedObjectModel alloc] init];
    model.entities = @[[self coffeeBeanMemoryEntity], [self brewTryMemoryEntity]];
    return model;
}

- (NSAttributeDescription *)pouraLedgerAttributeWithName:(NSString *)pouraFieldName tasteType:(NSAttributeType)pouraFieldType allowsBlank:(BOOL)allowsBlank {
    NSAttributeDescription *pouraAttribute = [[NSAttributeDescription alloc] init];
    pouraAttribute.name = pouraFieldName;
    pouraAttribute.attributeType = pouraFieldType;
    pouraAttribute.optional = allowsBlank;
    return pouraAttribute;
}

- (NSEntityDescription *)coffeeBeanMemoryEntity {
    NSEntityDescription *entity = [[NSEntityDescription alloc] init];
    entity.name = @"CoffeeBean";
    entity.managedObjectClassName = @"CoffeeBean";
    entity.properties = @[
        [self pouraLedgerAttributeWithName:@"beanId" tasteType:NSStringAttributeType allowsBlank:NO],
        [self pouraLedgerAttributeWithName:@"name" tasteType:NSStringAttributeType allowsBlank:NO],
        [self pouraLedgerAttributeWithName:@"origin" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"process" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"roastLevel" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"roastDate" tasteType:NSDateAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"openedDate" tasteType:NSDateAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"officialFlavorNotes" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"userNotes" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"remainingGrams" tasteType:NSDecimalAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"rating" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"createdAt" tasteType:NSDateAttributeType allowsBlank:NO],
        [self pouraLedgerAttributeWithName:@"updatedAt" tasteType:NSDateAttributeType allowsBlank:NO]
    ];
    return entity;
}

- (NSEntityDescription *)brewTryMemoryEntity {
    NSEntityDescription *entity = [[NSEntityDescription alloc] init];
    entity.name = @"BrewTry";
    entity.managedObjectClassName = @"BrewTry";
    entity.properties = @[
        [self pouraLedgerAttributeWithName:@"brewId" tasteType:NSStringAttributeType allowsBlank:NO],
        [self pouraLedgerAttributeWithName:@"beanId" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"beanName" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"method" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"grinderSetting" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"coffeeDose" tasteType:NSDecimalAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"waterAmount" tasteType:NSDecimalAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"waterTemperature" tasteType:NSDecimalAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"brewTimeSeconds" tasteType:NSDecimalAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"ratio" tasteType:NSDecimalAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"adjustmentNote" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"tasteNote" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"nextAdjustment" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"acidity" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"sweetness" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"bitterness" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"body" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"clarity" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"finish" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"rating" tasteType:NSInteger16AttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"flavorTags" tasteType:NSStringAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"isFavorite" tasteType:NSBooleanAttributeType allowsBlank:YES],
        [self pouraLedgerAttributeWithName:@"createdAt" tasteType:NSDateAttributeType allowsBlank:NO],
        [self pouraLedgerAttributeWithName:@"updatedAt" tasteType:NSDateAttributeType allowsBlank:NO]
    ];
    return entity;
}

@end
