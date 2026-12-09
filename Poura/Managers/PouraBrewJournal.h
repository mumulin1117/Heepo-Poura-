#pragma once
#import <Foundation/Foundation.h>
#import "BrewTry+CoreDataClass.h"
#import "CoffeeBean+CoreDataClass.h"

NS_ASSUME_NONNULL_BEGIN

@interface PouraBrewJournal : NSObject

@property (class, nonatomic, readonly) PouraBrewJournal *sharedJournal;

- (NSArray<BrewTry *> *)allBrewTriesSortedByRating:(BOOL)pouraSortsByRating;
- (NSArray<BrewTry *> *)brewTriesForBean:(CoffeeBean *)pouraBean;
- (nullable BrewTry *)latestBrewTry;
- (nullable BrewTry *)latestBrewTryForBean:(CoffeeBean *)pouraBean;
- (nullable BrewTry *)bestCupForBean:(CoffeeBean *)pouraBean;
- (BrewTry *)beginBrewTryDraft;
- (void)sealBrewTry:(BrewTry *)pouraBrew;
- (void)discardBrewTry:(BrewTry *)pouraBrew;
- (void)toggleBestCupForBrewTry:(BrewTry *)pouraBrew;
- (void)sweepPreviewCupsIfNeeded;
- (void)clearPouraLocalJournal;

@end

NS_ASSUME_NONNULL_END
