#import "PouraBeanCellar.h"
#import "PouraGroundsVault.h"

@implementation PouraBeanCellar

+ (PouraBeanCellar *)sharedCellar {
    static PouraBeanCellar *pouraCellar;
    static dispatch_once_t pouraCellarOnce;
    dispatch_once(&pouraCellarOnce, ^{ pouraCellar = [[PouraBeanCellar alloc] init]; });
    return pouraCellar;
}

- (NSArray<CoffeeBean *> *)allShelfBeans {
    NSFetchRequest *pouraShelfRequest = [NSFetchRequest fetchRequestWithEntityName:@"CoffeeBean"];
    pouraShelfRequest.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"createdAt" ascending:NO]];
    NSError *pouraShelfError = nil;
    NSArray *pouraBeans = [[PouraGroundsVault sharedVault].brewDeskContext executeFetchRequest:pouraShelfRequest error:&pouraShelfError];
    return pouraBeans ?: @[];
}

- (CoffeeBean *)beanFromShelfWithId:(NSString *)pouraBeanId {
    NSFetchRequest *pouraBeanRequest = [NSFetchRequest fetchRequestWithEntityName:@"CoffeeBean"];
    pouraBeanRequest.fetchLimit = 1;
    pouraBeanRequest.predicate = [NSPredicate predicateWithFormat:@"beanId == %@", pouraBeanId];
    NSError *pouraBeanError = nil;
    return [[PouraGroundsVault sharedVault].brewDeskContext executeFetchRequest:pouraBeanRequest error:&pouraBeanError].firstObject;
}

- (CoffeeBean *)freshestShelfBean {
    return self.allShelfBeans.firstObject;
}

- (CoffeeBean *)beginBeanCard {
    NSManagedObjectContext *context = [PouraGroundsVault sharedVault].brewDeskContext;
    CoffeeBean *pouraBean = [NSEntityDescription insertNewObjectForEntityForName:@"CoffeeBean" inManagedObjectContext:context];
    NSDate *now = [NSDate date];
    pouraBean.beanId = NSUUID.UUID.UUIDString;
    pouraBean.name = @"";
    pouraBean.createdAt = now;
    pouraBean.updatedAt = now;
    pouraBean.rating = @0;
    return pouraBean;
}

- (void)shelveBean:(CoffeeBean *)pouraBean {
    pouraBean.updatedAt = [NSDate date];
    if (pouraBean.beanId.length) {
        NSManagedObjectContext *context = [PouraGroundsVault sharedVault].brewDeskContext;
        NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"BrewTry"];
        request.predicate = [NSPredicate predicateWithFormat:@"beanId == %@", pouraBean.beanId];
        NSArray<NSManagedObject *> *pouraBrews = [context executeFetchRequest:request error:nil] ?: @[];
        for (NSManagedObject *pouraBrew in pouraBrews) {
            [pouraBrew setValue:pouraBean.name forKey:@"beanName"];
            [pouraBrew setValue:[NSDate date] forKey:@"updatedAt"];
        }
    }
    [[PouraGroundsVault sharedVault] sealBrewLedger];
}

- (void)discardBeanAndItsBrews:(CoffeeBean *)pouraBean {
    NSManagedObjectContext *context = [PouraGroundsVault sharedVault].brewDeskContext;
    if (pouraBean.beanId.length) {
        NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"BrewTry"];
        request.predicate = [NSPredicate predicateWithFormat:@"beanId == %@", pouraBean.beanId];
        NSArray<NSManagedObject *> *pouraBrews = [context executeFetchRequest:request error:nil] ?: @[];
        for (NSManagedObject *pouraBrew in pouraBrews) {
            [context deleteObject:pouraBrew];
        }
    }
    [context deleteObject:pouraBean];
    [[PouraGroundsVault sharedVault] sealBrewLedger];
}

@end
