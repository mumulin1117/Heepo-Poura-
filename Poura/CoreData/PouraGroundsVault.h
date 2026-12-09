#pragma once
#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface PouraGroundsVault : NSObject

@property (class, nonatomic, readonly) PouraGroundsVault *sharedVault;
@property (nonatomic, readonly) NSPersistentContainer *container;
@property (nonatomic, readonly) NSManagedObjectContext *brewDeskContext;

- (NSManagedObjectModel *)buildPouraTasteLedgerModel;
- (BOOL)openDirectory:(NSURL *)directory error:(NSError **)error;
- (void)closeJournal;
- (void)sealBrewLedger;

@end

NS_ASSUME_NONNULL_END
