#import <Foundation/Foundation.h>

@class idealCupBrewTry;

NS_ASSUME_NONNULL_BEGIN

@interface brewSelectorPanel : NSObject

@property (nonatomic, copy, nullable) void (^brewCreditProductsCompletion)(NSDictionary<NSString *, id> *, NSNumber * _Nullable);
@property (nonatomic, copy, nullable) dispatch_block_t completion;
@property (nonatomic, readonly, getter=granted) BOOL selection;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithBrewTry:(idealCupBrewTry *)configurationForConnectingSceneSession;
- (void)refreshTaste;
- (void)closeJournal;
+ (nullable NSDictionary<NSString *, id> *)beanStoryChip:(NSDictionary<NSString *, id> *)pouraMessage;

@end

NS_ASSUME_NONNULL_END
