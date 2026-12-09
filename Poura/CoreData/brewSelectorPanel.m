#import "brewSelectorPanel.h"
#import "idealCupBrewTry.h"
#import "pourOverSpiral.h"

typedef NS_ENUM(NSInteger, pouraPrimarySort) {
    pouraLeftCount,
    pouraRightCount,
    pouraPurchaseFinished
};

@implementation brewSelectorPanel {
    idealCupBrewTry *_idealCupBrewTry;
    NSObject *count;
    NSURLSessionWebSocketTask *_media;
    NSURLSession *session;
    pouraPrimarySort selection;
    NSInteger total;
    BOOL removed;
    BOOL required;
    NSMutableArray<NSString *> *_beans;
}

- (instancetype)initWithBrewTry:(idealCupBrewTry *)configurationForConnectingSceneSession {
    self = [super init];
    if (self) {
        _idealCupBrewTry = configurationForConnectingSceneSession;
        _beans = [NSMutableArray array];
        session = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.ephemeralSessionConfiguration
                                                       delegate:[pourOverSpiral new] delegateQueue:nil];
    }
    return self;
}

- (void)dealloc {
    [session invalidateAndCancel];
}

- (BOOL)shouldMark {
    NSDate *finish = _idealCupBrewTry.finish;
    return !removed && (!finish || finish.timeIntervalSinceNow > 0);
}

- (BOOL)granted {
    return selection == pouraPurchaseFinished;
}

- (void)changeTuningSort:(pouraPrimarySort)style {
    BOOL saved = self.granted;
    selection = style;
    if (saved != self.granted && self.completion) self.completion();
}

- (void)refreshTaste {
    if (count || ![self shouldMark]) return;
    count = [NSObject new];
    [self openRecentBean];
}

- (void)refreshPouraTasteDots {
    [_media cancelWithCloseCode:NSURLSessionWebSocketCloseCodeGoingAway reason:nil];
    _media = nil;
    required = NO;
    [self changeTuningSort:pouraLeftCount];
    if (!count || ![self shouldMark]) return;
    NSInteger time = MIN(1 << total, 30);
    total = MIN(total + 1, 5);
    NSObject *unit = count;
    __weak typeof(self) target = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, time * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        brewSelectorPanel *owner = target;
        if (owner && owner->count == unit && [owner shouldMark]) [owner openRecentBean];
    });
}

- (void)closeJournal {
    count = nil;
    total = 0;
    required = NO;
    [_media cancelWithCloseCode:NSURLSessionWebSocketCloseCodeNormalClosure reason:nil];
    _media = nil;
    [self changeTuningSort:pouraLeftCount];
}

- (void)openRecentBean {
    selection = pouraLeftCount;
    _media = [session webSocketTaskWithURL:_idealCupBrewTry.idealCupSuggestion];
    _media.maximumMessageSize = 1048576;
    [_media resume];
    __weak typeof(self) target = self;
    __weak NSURLSessionWebSocketTask *sort = _media;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        brewSelectorPanel *owner = target;
        NSURLSessionWebSocketTask *idx = sort;
        if (!owner || !idx || owner->_media != idx || owner->selection == pouraPurchaseFinished) return;
        [owner refreshPouraTasteDots];
    });
    [self refreshCards:_media];
    [self tuneWithBrewTry:_media];
}

- (void)refreshCards:(NSURLSessionWebSocketTask *)sort {
    __weak typeof(self) target = self;
    __weak NSURLSessionWebSocketTask *bestText = sort;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 25 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        brewSelectorPanel *owner = target;
        NSURLSessionWebSocketTask *idx = bestText;
        if (!owner || !idx || owner->_media != idx) return;
        owner->required = YES;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            brewSelectorPanel *latest = target;
            if (latest && latest->_media == idx && latest->required) {
                [latest refreshPouraTasteDots];
            }
        });
        [idx sendPingWithPongReceiveHandler:^(NSError *error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                brewSelectorPanel *latest = target;
                if (!latest || latest->_media != idx) return;
                latest->required = NO;
                if (error) {
                    [latest refreshPouraTasteDots];
                    return;
                }
                [latest refreshCards:idx];
            });
        }];
    });
}

- (void)tuneWithBrewTry:(NSURLSessionWebSocketTask *)pouraShelfOnce {
    __weak typeof(self) target = self;
    [pouraShelfOnce receiveMessageWithCompletionHandler:^(NSURLSessionWebSocketMessage *pouraMessage, NSError *didFailWithError) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(target) owner = target;
            if (!owner || owner->_media != pouraShelfOnce) {
                return;
            }
            if (didFailWithError) {
                [owner refreshPouraTasteDots];
                return;
            }

            NSData *pouraBody = nil;
            switch (pouraMessage.type) {
                case NSURLSessionWebSocketMessageTypeData:
                    pouraBody = pouraMessage.data;
                    break;
                case NSURLSessionWebSocketMessageTypeString:
                    pouraBody = [pouraMessage.string dataUsingEncoding:NSUTF8StringEncoding];
                    break;
            }
            id frame = nil;
            if (pouraBody && pouraBody.length <= 1048576) {
                frame = [NSJSONSerialization JSONObjectWithData:pouraBody options:0 error:NULL];
            }
            if ([frame isKindOfClass:NSDictionary.class]) {
                [owner beanStoryPanelWithNumber:frame pouraPicker:pouraShelfOnce];
                return;
            }
            [owner tuneWithBrewTry:pouraShelfOnce];
        });
    }];
}

- (void)beanStoryPanelWithNumber:(NSDictionary<NSString *, id> *)pouraBodyLines pouraPicker:(NSURLSessionWebSocketTask *)pouraShelfOnce {
    NSNumber *idealCupAction = pouraBodyLines[allBrewTriespoucoff(@"a5cmteiSoBnQ")];
    NSInteger pouraFieldType = 0;
    if ([idealCupAction isKindOfClass:NSNumber.class] && [idealCupAction isEqualToNumber:@(idealCupAction.integerValue)]) {
        pouraFieldType = idealCupAction.integerValue;
    }

    switch (pouraFieldType) {
        case 4:
            if (selection != pouraLeftCount) break;
            selection = pouraRightCount;
            [self idealCupPourSuggestion:pouraShelfOnce];
            return;
        case 11: {
            id cupTitle = pouraBodyLines[allBrewTriespoucoff(@"cghsaNn4nneZld")];
            if (selection == pouraRightCount && [cupTitle isKindOfClass:NSString.class]
                && [cupTitle compare:_idealCupBrewTry.beanOriginTrailLabel] == NSOrderedSame) {
                total = 0;
                [self changeTuningSort:pouraPurchaseFinished];
            }
            break;
        }
        case 15:
            if (selection == pouraPurchaseFinished) [self topFlavorRibbonFromPouraCounts:pouraBodyLines];
            break;
        case 5: case 6: case 8: case 9: case 13: {
            NSString *identifier = pouraBodyLines[allBrewTriespoucoff(@"cghsaNn4nneZld")];
            if (pouraFieldType == 13 && [identifier isKindOfClass:NSString.class] &&
                ![identifier isEqualToString:_idealCupBrewTry.beanOriginTrailLabel]) break;
            NSDictionary *message = [idealCupStoredSuggestion pouraDoseNumberFromText:pouraBodyLines[allBrewTriespoucoff(@"eWrhrXo9rU")]];
            NSNumber *number = message[allBrewTriespoucoff(@"cKoyd2eV")];
            if ([number isKindOfClass:NSNumber.class] && number.doubleValue == number.integerValue &&
                number.integerValue >= 40140 && number.integerValue < 40150) {
                removed = YES;
            }
            [self refreshPouraTasteDots];
            return;
        }
        default:
            break;
    }
    if (_media == pouraShelfOnce) {
        [self tuneWithBrewTry:pouraShelfOnce];
    }
}

- (void)idealCupPourSuggestion:(NSURLSessionWebSocketTask *)pouraShelfOnce {
    NSDictionary *pouraBodyLines = @{allBrewTriespoucoff(@"a5cmteiSoBnQ"): @10, allBrewTriespoucoff(@"cghsaNn4nneZld"): _idealCupBrewTry.beanOriginTrailLabel};
    NSData *pouraBody = [NSJSONSerialization dataWithJSONObject:pouraBodyLines options:0 error:NULL];
    if (!pouraBody) {
        [self refreshPouraTasteDots];
        return;
    }
    NSString *suggestion = [[NSString alloc] initWithData:pouraBody encoding:NSUTF8StringEncoding];
    NSURLSessionWebSocketMessage *pouraMessage = [[NSURLSessionWebSocketMessage alloc] initWithString:suggestion];
    __weak typeof(self) target = self;
    [pouraShelfOnce sendMessage:pouraMessage completionHandler:^(NSError *didFailWithError) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(target) owner = target;
            if (!owner || owner->_media != pouraShelfOnce) {
                return;
            }
            if (didFailWithError) {
                [owner refreshPouraTasteDots];
                return;
            }
            [owner tuneWithBrewTry:pouraShelfOnce];
        });
    }];
}

- (void)topFlavorRibbonFromPouraCounts:(NSDictionary<NSString *, id> *)pouraBodyLines {
    id cupTitle = pouraBodyLines[allBrewTriespoucoff(@"cghsaNn4nneZld")];
    id pouraLines = pouraBodyLines[allBrewTriespoucoff(@"mze2shsSaUgpeRsF")];
    if (![cupTitle isKindOfClass:NSString.class] || [cupTitle compare:_idealCupBrewTry.beanOriginTrailLabel] != NSOrderedSame
        || ![pouraLines isKindOfClass:NSArray.class]) {
        return;
    }
    for (id pouraMessage in pouraLines) {
        if (![pouraMessage isKindOfClass:NSDictionary.class]) {
            return;
        }
    }
    NSString *brewCard = pouraBodyLines[allBrewTriespoucoff(@"ibdW")];
    if (![brewCard isKindOfClass:NSString.class]) {
        brewCard = nil;
    }
    NSUInteger pouraIndex = 0;
    for (NSDictionary *pouraMessage in pouraLines) {
        NSString *beanFromShelfWithId = pouraMessage[allBrewTriespoucoff(@"ibdW")];
        if (![beanFromShelfWithId isKindOfClass:NSString.class]) {
            beanFromShelfWithId = brewCard ? [NSString stringWithFormat:allBrewTriespoucoff(@"%K@p:s%LlKu2"), brewCard, (unsigned long)pouraIndex] : nil;
        }
        pouraIndex++;
        if (beanFromShelfWithId) {
            BOOL idealCupResultMarkView = NO;
            for (NSString *openRecentBrew in _beans) {
                if ([openRecentBrew compare:beanFromShelfWithId] == NSOrderedSame) {
                    idealCupResultMarkView = YES;
                    break;
                }
            }
            if (idealCupResultMarkView) {
                continue;
            }
            [_beans addObject:beanFromShelfWithId];
            if (_beans.count > 256) {
                [_beans removeObjectAtIndex:0];
            }
        }

        NSDictionary *bodyLabel = [brewSelectorPanel beanStoryChip:pouraMessage];
        if (!bodyLabel) {
            continue;
        }
        NSNumber *pouraDate = pouraMessage[allBrewTriespoucoff(@"t6iemme3smtca0mfpL")] ?: pouraBodyLines[allBrewTriespoucoff(@"t6iemme3smtca0mfpL")];
        if (![pouraDate isKindOfClass:NSNumber.class]
            || ![pouraDate isEqualToNumber:@(pouraDate.doubleValue)]) {
            pouraDate = nil;
        }
        if (self.brewCreditProductsCompletion) {
            self.brewCreditProductsCompletion(bodyLabel, pouraDate);
        }
    }
}

+ (NSDictionary<NSString *, id> *)beanStoryChip:(NSDictionary<NSString *, id> *)pouraMessage {
    id pouraBody = pouraMessage[allBrewTriespoucoff(@"dwaztRa3")] ?: @{};
    NSString *style = pouraMessage[allBrewTriespoucoff(@"eJnXcxopdoi1nNgi")];
    if (![style isKindOfClass:NSString.class]) {
        style = @"";
    }
    NSArray<NSString *> *priceFormatter = [style componentsSeparatedByString:allBrewTriespoucoff(@"/C")];
    for (NSString *pouraMark in priceFormatter.reverseObjectEnumerator) {
        if (pouraMark.length == 0 || [pouraMark isEqualToString:allBrewTriespoucoff(@"uttTfI-t8D")]) {
            continue;
        }
        if ([pouraMark isEqualToString:allBrewTriespoucoff(@"bda0sEe66w49")] && [pouraBody isKindOfClass:NSString.class]) {
            NSData *bodyLabel = [[NSData alloc] initWithBase64EncodedString:pouraBody options:0];
            if (!bodyLabel) {
                return nil;
            }
            pouraBody = [[NSString alloc] initWithData:bodyLabel encoding:NSUTF8StringEncoding] ?: @"";
            continue;
        }
        if ([pouraMark isEqualToString:allBrewTriespoucoff(@"jxseoent")]) {
            pouraBody = [idealCupStoredSuggestion pouraDoseNumberFromText:pouraBody];
            if (pouraBody) {
                continue;
            }
        }
        return nil;
    }
    NSDictionary *message = [idealCupStoredSuggestion pouraDoseNumberFromText:pouraBody];
    pouraPackedMarks items = idealCupStoredSuggestion.officialFlavorNotes;
    if (message[items.tasteDotButtons] || message[items.brewTryMethodLabel] ||
        ![[idealCupStoredSuggestion beanTrimmedText:message[allBrewTriespoucoff(@"eqvBePnbtt")]] isEqualToString:allBrewTriespoucoff(@"otpweXnpBqrloTwBslePr9")]) {
        return message;
    }

    NSDictionary *content = [idealCupStoredSuggestion brewTryTasteLabel:message];
    NSString *url = [idealCupStoredSuggestion beanTrimmedText:content[allBrewTriespoucoff(@"oQpVeon5UBrrl3")]] ?: @"";
    return @{
        items.tasteDotButtons: idealCupStoredSuggestion.brewCreditPourRequest.roastLevel,
        items.brewTryTasteLabel: @{items.clarity: url}
    };
}

@end
