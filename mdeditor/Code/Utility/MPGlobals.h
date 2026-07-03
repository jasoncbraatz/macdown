//
//  MPGlobals.h
//  mdeditor
//
//  Created by Tzu-ping Chung on 02/12.
//  Copyright (c) 2014 Tzu-ping Chung . All rights reserved.
//

#import "version.h"

// These should match the main bundle's values.
static NSString * const kMPApplicationName = @"mdeditor";

#ifdef DEBUG
static NSString * const kMPApplicationBundleIdentifier = @"com.jasoncbraatz.mdeditor-debug";
#else
static NSString * const kMPApplicationBundleIdentifier = @"com.jasoncbraatz.mdeditor";
#endif

static NSString * const kMPApplicationSuiteName = @"com.jasoncbraatz.mdeditor";

static NSString * const MPCommandInstallationPath = @"/usr/local/bin/mdeditor";
static NSString * const kMPCommandName = @"mdeditor";

static NSString * const kMPHelpKey = @"help";
static NSString * const kMPVersionKey = @"version";

static NSString * const kMPFilesToOpenKey = @"filesToOpenOnNextLaunch";
static NSString * const kMPPipedContentFileToOpen = @"pipedContentFileToOpenOnNextLaunch";
