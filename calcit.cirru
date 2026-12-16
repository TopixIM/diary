
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |cumulo-reel.calcit/ |respo-feather.calcit/ |alerts.calcit/
      :type-slots $ {} $ :dispatch-op 'app.schema/ClientOp
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |recollect/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |calcit.std/ |calcit-wss/
      :type-slots $ {} $ :dispatch-op 'app.schema/ClientOp
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*awaiting-snapshot? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *awaiting-snapshot? true
          :examples $ []
          :schema $ quote $ Ref Bool
        '*mounted? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *mounted? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*resync-attempted? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *resync-attempted? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            {} $ :states $ {}
              :cursor $ []
          :examples $ []
          :schema $ quote $ Ref (Map Tag respo.schema/StateValue)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store (StorePayload :initial)
          :examples $ []
          :schema $ quote $ Ref StorePayload
        'BrowserDate $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait BrowserDate
            .get-hours $ Fn app.client/BrowserDate $ -> Number
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :get-hours |getHours
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'StorePayload $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum StorePayload (:initial)
            :offline $ Option app.schema/ClientSnapshot
            :online app.schema/ClientSnapshot
          :examples $ []
          :schema $ quote EnumDef
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! () (reset! *awaiting-snapshot? true)
            let
                location $ browser/location-host
                host $ location :hostname
                port $ config/site :port
                opened $ fn (event) (simulate-login!) &unit
                closed $ fn (event) (reset! *awaiting-snapshot? true)
                  reset! *store $ StorePayload :offline $ store-snapshot @*store
                  notify-render!
                  js/console.error "|Lost connection!"
                  , &unit
                failed $ fn (error) (reject-server-data! :wire) &unit
              ws-edn.client/ws-connect-typed!
                if config/dev? (str |ws:// host |: port) |wss://diary.chenyong.life/ws
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper $ {}
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error (Some failed) :on-data $ Some on-server-data
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'current-hour! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn current-hour! ()
            let
                now $ js-cast (calcit.js/new js/Date) 'app.client/BrowserDate
              now .get-hours
          :examples $ []
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
          :tags $ #{} :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |checked-date-preserves-zero-hour)
            :code $ quote $ assert= 0 (current-hour!)
            :tags $ #{} :browser-date-contract
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch op
            match op
              (:states cursor s)
                do
                  reset! *states $ update-states (deref *states) cursor s
                  notify-render!
              (:effect/connect) (connect!)
              _ $ ws-send! $ to-server-op op
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ClientOp (-> Unit) (:features :io :js-ffi :state)
          :tags $ #{} :js-ffi
        'dispatch-host! $ %{} 'CodeEntry
          :doc "|在宿主（JS）边界把未检查的 op 解码为 ClientOp 后分发；Respo 渲染直接使用带类型的 dispatch!。"
          :code $ quote $ defn dispatch-host! (op)
            dispatch! $ app.schema/decode-client-dispatch-op op
            , &unit
          :examples $ []
          :schema $ quote $ Fn Input (-> Unit) (:generics Input) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            reset! *mounted? true
            render-app!
            connect!
            on-page-touch $ fn ()
              match @*store
                (:offline _) (connect!)
                _ &unit
              , &unit
            visibility-heartbeat
              fn ()
                match @*store
                  (:online _)
                    ws-send! $ schema/Op :effect/ping
                  _ &unit
                , &unit
              , nil
            println "|App started!"
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            match (query-selector |.app)
              (:none) nil
              (:some element) element
          :examples $ []
          :schema $ quote $ Fn
            -> $ JsNullish respo.dom/DomElement
            :features :js-ffi
        'notify-render! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn notify-render! ()
            when @*mounted? $ render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (data)
            let
                base $ match (store-snapshot @*store)
                  (:some snapshot) (:raw snapshot)
                  (:none) (TwigVal :nil)
              match (try-client-message base data @*awaiting-snapshot?)
                (:ok next)
                  match next
                    (:some snapshot)
                      do (reset! *resync-attempted? false) (reset! *awaiting-snapshot? false)
                        reset! *store $ StorePayload :online snapshot
                        notify-render!
                    (:none) &unit
                (:err stage) (reject-server-data! stage)
            , &unit
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Unit) (:features :io :js-ffi :state)
          :tags $ #{} :js-ffi
        'reject-server-data! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reject-server-data! (stage) (js/console.warn |Client-sync-rejected stage) (reset! *awaiting-snapshot? true)
            when (not @*resync-attempted?) (reset! *resync-attempted? true) (connect!)
            , &unit
          :examples $ []
          :schema $ quote $ Fn Tag (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            let
                show-hud! $ js-cast hud! $ Fn String (JsNullish String) (-> Unit) (:features :js-ffi)
              if
                or
                  .some? $ js-nullish->option client-errors
                  .some? $ js-nullish->option server-errors
                show-hud! |error $ str
                  match (js-nullish->option client-errors)
                    (:none) |
                    (:some value) (str value)
                  , &newline $ match (js-nullish->option server-errors)
                    (:none) |
                    (:some value) (str value)
                do (clear-cache!) (render-app!) (show-hud! |ok~ |Ok)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            let
                raw-states $ deref *states
                states $ match (&map:get raw-states :states)
                  (:some s)
                    match s
                      (Map m) m
                      _ $ {}
                  (:none) ({})
                store $ deref *store
              render! (mount-target) (comp-container states store) dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ config/site :storage-key
              (:some text)
                match (schema/try-parse-credentials text)
                  (:ok credentials)
                    do (println "|Found storage.")
                      dispatch! $ schema/ClientOp :user/log-in credentials
                      dispatch! $ schema/ClientOp :session/set-cursor $ if
                        < (current-hour!) 4
                        util/get-yesterday!
                        util/get-today!
                      , &unit
                  (:err _) (js/console.warn |Invalid-saved-credentials)
              (:none) (println "|Found no storage.")
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'store-snapshot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn store-snapshot (state)
            match state
              (:online snapshot) (Some snapshot)
              (:offline snapshot) snapshot
              (:initial) None
          :examples $ []
          :schema $ quote $ Fn StorePayload
            -> $ Option schema/ClientSnapshot
        'to-server-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn to-server-op (op)
            match op
              (:states _ _) (raise |local-state-op-cannot-be-sent)
              (:session/connect) (schema/Op :session/connect)
              (:session/disconnect) (schema/Op :session/disconnect)
              (:session/remove-message message) (schema/Op :session/remove-message message)
              (:session/set-cursor cursor) (schema/Op :session/set-cursor cursor)
              (:session/merge-cursor patch) (schema/Op :session/merge-cursor patch)
              (:user/log-in credentials) (schema/Op :user/log-in credentials)
              (:user/sign-up credentials) (schema/Op :user/sign-up credentials)
              (:user/log-out) (schema/Op :user/log-out)
              (:router/change router) (schema/Op :router/change router)
              (:diary/add-one diary) (schema/Op :diary/add-one diary)
              (:diary/change change) (schema/Op :diary/change change)
              (:diary/copy-yesterday payload) (schema/Op :diary/copy-yesterday payload)
              (:today today) (schema/Op :today today)
              (:effect/persist) (schema/Op :effect/persist)
              (:effect/ping) (schema/Op :effect/ping)
              (:effect/pong) (schema/Op :effect/pong)
              (:effect/connect) (schema/Op :effect/connect)
              (:reel/reset) (schema/Op :reel/reset)
              (:reel/merge) (schema/Op :reel/merge)
          :examples $ []
          :schema $ quote $ Fn schema/ClientOp (-> schema/Op)
          :tests $ [] $ %{} 'TestEntry (:name |sends-op-with-server-nominal-type)
            :code $ quote $ do
              assert= :user/log-in $ &enum:nth
                parse-cirru-edn-as
                  format-cirru-edn $ to-server-op $ schema/ClientOp :user/log-in ([] |name |password)
                  , app.schema/Op
                , 0
              assert= :session/set-cursor $ &enum:nth
                parse-cirru-edn-as
                  format-cirru-edn $ to-server-op $ schema/ClientOp :session/set-cursor
                    %{} app.util/DateInfo (:year 2026) (:month 9) (:day 29)
                  , app.schema/Op
                , 0
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            respo.core :refer $ render! clear-cache! realize-ssr!
            respo.cursor :refer $ update-states
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            cumulo-util.core :refer $ on-page-touch visibility-heartbeat
            |url-parse :default url-parse
            |bottom-tip :default hud!
            |./calcit.build-errors :default client-errors
            |../js-out/calcit.build-errors :default server-errors
            app.util :as util
            js-ffi.browser :as browser
            app.client-state :refer $ try-client-message
            respo.ffi.browser :refer $ query-selector
            recollect.edn-diff :refer $ TwigVal
    'app.client-state $ %{} 'FileEntry
      :defs $ {}
        'try-client-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-client-message (base message awaiting-snapshot?)
            match message
              (:list items)
                let
                    n $ .len items
                  cond
                      = n 2
                      match (&list:nth items 0)
                        (:tag kind)
                          if (= kind |patch)
                            match (&list:nth items 1)
                              (:list raw-changes)
                                match (try-client-patch base raw-changes awaiting-snapshot?)
                                  (:ok snapshot)
                                    Result :ok $ Some snapshot
                                  (:err stage) (Result :err stage)
                              _ $ Result :err :patch-message
                            Result :err :message-envelope
                        _ $ Result :err :message-envelope
                    (= n 1)
                      match (&list:nth items 0)
                        (:tag kind)
                          if (= kind |effect/pong) (Result :ok None) (Result :err :message-envelope)
                        _ $ Result :err :message-envelope
                    true $ Result :err :message-envelope
              _ $ Result :err :message-envelope
          :examples $ []
          :schema $ quote $ Fn TwigVal EdnValue Bool
            -> $ Result (Option schema/ClientSnapshot) Tag
          :tests $ []
            %{} 'TestEntry (:name |rejects-map)
              :code $ quote $ assert= (Result :err :message-envelope)
                try-client-message (TwigVal :nil)
                  EdnValue :map $ {}
                  , false
            %{} 'TestEntry (:name |rejects-unknown)
              :code $ quote $ assert= (Result :err :message-envelope)
                try-client-message (TwigVal :nil)
                  .unwrap $ edn:parse "|[] :unknown"
                  , false
            %{} 'TestEntry (:name |rejects-extra-pong-payload)
              :code $ quote $ assert= (Result :err :message-envelope)
                try-client-message (TwigVal :nil)
                  .unwrap $ edn:parse "|[] :effect/pong |extra"
                  , false
            %{} 'TestEntry (:name |rejects-missing-patch)
              :code $ quote $ assert= (Result :err :message-envelope)
                try-client-message (TwigVal :nil)
                  .unwrap $ edn:parse "|[] :patch"
                  , false
            %{} 'TestEntry (:name |pong-does-not-replace-snapshot)
              :code $ quote $ assert= (Result :ok None)
                try-client-message (TwigVal :nil)
                  .unwrap $ edn:parse "|[] :effect/pong"
                  , true
        'try-client-patch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-client-patch (base raw-changes awaiting-snapshot?)
            match (edn->twig-changes raw-changes)
              (:err _) (Result :err :patch-message)
              (:ok checked)
                if
                  and awaiting-snapshot? $ not $ match (destruct-list checked)
                    (:none) false
                    (:some initial-snapshot remaining-changes)
                      match initial-snapshot
                        (:replace _) true
                        _ false
                  Result :err :snapshot-required
                  match (try-patch-twig-val base checked)
                    (:err _) (Result :err :patch-path)
                    (:ok next)
                      match (schema/try-decode-client-store next)
                        (:err _) (Result :err :store-shape)
                        (:ok typed)
                          Result :ok $ schema/ClientSnapshot :raw next :store typed
          :examples $ []
          :schema $ quote $ Fn TwigVal (List EdnValue) Bool
            -> $ Result schema/ClientSnapshot Tag
          :tests $ []
            %{} 'TestEntry (:name |retains-raw-and-decoded-state-across-patches)
              :code $ quote $ let
                  today $ app.util/DateInfo :year 2026 :month 9 :day 29
                  r $ schema/ClientRouter :name :home :data $ schema/RouterData :empty
                  s $ schema/Session :id 9 :nickname | :messages ({}) :router (schema/Router :name :home :data None) :cursor today :user-id None
                  base-store $ schema/ClientStore :logged-in? false :reel-length 0 :count 1 :color |#123456 :router r :today today :session s :user None :diary None
                  raw-twig $ schema/client-store->twig-val base-store
                  ops-of $ fn (changes)
                    hint-fn $ Fn (List TwigChange)
                      -> $ List EdnValue
                    match
                      .unwrap $ edn:parse $ recollect.edn-diff/format-patch-frame changes
                      (:list items)
                        match (&list:nth items 1)
                          (:list raw-ops) raw-ops
                          _ $ raise |Expected-ops-list
                      _ $ raise |Expected-frame-list
                  initial-snapshot $ match
                    try-client-patch (TwigVal :nil)
                      ops-of $ [] $ TwigChange :replace raw-twig
                      , true
                    (:ok snapshot) snapshot
                    (:err _) (raise |Expected-valid-client-snapshot)
                  second $ match
                    try-client-patch (:raw initial-snapshot)
                      ops-of $ [] $ TwigChange :assoc (TwigKey :tag |count) (TwigVal :number 2)
                      , false
                    (:ok snapshot) snapshot
                    (:err _) (raise |Expected-valid-client-snapshot)
                  third $ match
                    try-client-patch (:raw second)
                      ops-of $ [] $ TwigChange :update (TwigKey :tag |session)
                        TwigChange :assoc (TwigKey :tag |nickname) (TwigVal :string |Ada)
                      , false
                    (:ok snapshot) snapshot
                    (:err _) (raise |Expected-valid-client-snapshot)
                do
                  assert= 1 $ :count $ :store initial-snapshot
                  assert= 2 $ :count $ :store second
                  assert= |Ada $ :nickname $ :session (:store third)
                  assert= (:store third)
                    schema/decode-client-store $ :raw third
                  assert= | $ :nickname $ :session (:store initial-snapshot)
            %{} 'TestEntry (:name |rejects-unknown-operation)
              :code $ quote $ let
                  bad-op $ .unwrap $ edn:parse "|[] :unknown |private"
                assert= (Result :err :patch-message)
                  try-client-patch
                    TwigVal :map $ []
                    [] bad-op
                    , false
            %{} 'TestEntry (:name |rejects-wrong-arity)
              :code $ quote $ let
                  bad-op $ .unwrap $ edn:parse "|[] :assoc :count"
                assert= (Result :err :patch-message)
                  try-client-patch
                    TwigVal :map $ []
                    [] bad-op
                    , false
            %{} 'TestEntry (:name |rejects-missing-path)
              :code $ quote $ let
                  op $ .unwrap $ edn:parse "|[] :update :missing $ [] :replace |private"
                assert= (Result :err :patch-path)
                  try-client-patch
                    TwigVal :map $ []
                    [] op
                    , false
            %{} 'TestEntry (:name |rejects-wrong-container)
              :code $ quote $ let
                  base $ TwigVal :map $ []
                    schema/twig-tag-entry |count $ TwigVal :number 1
                  op $ .unwrap $ edn:parse "|[] :update :count $ [] :assoc :child 1"
                assert= (Result :err :patch-path)
                  try-client-patch base ([] op) false
            %{} 'TestEntry (:name |rejects-deep-field-type)
              :code $ quote $ let
                  today $ app.util/DateInfo :year 2026 :month 9 :day 29
                  r $ schema/ClientRouter :name :home :data $ schema/RouterData :empty
                  s $ schema/Session :id 9 :nickname | :messages ({}) :router (schema/Router :name :home :data None) :cursor today :user-id None
                  base-store $ schema/ClientStore :logged-in? false :reel-length 0 :count 1 :color |#123456 :router r :today today :session s :user None :diary None
                  raw-twig $ schema/client-store->twig-val base-store
                  bad-op $ .unwrap $ edn:parse "|[] :update :session $ [] :assoc :nickname 42"
                assert= (Result :err :store-shape)
                  try-client-patch raw-twig ([] bad-op) false
            %{} 'TestEntry (:name |rejects-incremental-during-resync)
              :code $ quote $ let
                  op $ .unwrap $ edn:parse "|[] :assoc :count 2"
                assert= (Result :err :snapshot-required)
                  try-client-patch
                    TwigVal :map $ []
                    [] op
                    , true
            %{} 'TestEntry (:name |rejects-empty-initial-batch)
              :code $ quote $ assert= (Result :err :snapshot-required)
                try-client-patch (TwigVal :nil) ([]) true
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client-state
          :require (app.schema :as schema)
            recollect.edn-diff :refer $ TwigVal TwigEntry TwigKey TwigChange edn->twig-changes try-patch-twig-val
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'checked-child-states $ %{} 'CodeEntry
          :doc "|在组件入口校验子状态 Map 的 Tag 键；cursor 与 data 保持异构，不改变框架的混合 cursor 合同。"
          :code $ quote $ defn checked-child-states (states key)
            let
                child $ >> states key
              &map:fold-kv child child $ fn (acc k _)
                hint-fn $ Fn respo.schema/States respo.schema/StateValue respo.schema/StateValue $ -> respo.schema/States
                match k
                  (Tag _) acc
                  _ $ raise |Expected-tag-state-key
          :examples $ []
          :schema $ quote $ Fn StateInput Tag (-> respo.schema/States) (:generics StateInput) (:features :js-ffi)
          :tests $ []
            %{} 'TestEntry (:name |preserves-data-and-mixed-cursor)
              :code $ quote $ let
                  data $ app.schema/DiaryEditorState :text |draft
                  root $ {}
                    :cursor $ [] :panel |item 7
                    :diary $ {} $ :data data
                  child $ checked-child-states root :diary
                assert= (get child :data) (Some data)
                assert= (get child :cursor)
                  Some $ [] :panel |item 7 :diary
                assert= (get root :cursor)
                  Some $ [] :panel |item 7
            %{} 'TestEntry (:name |missing-branch-keeps-empty-seed)
              :code $ quote $ assert=
                {} $ :cursor $ [] :diary
                checked-child-states ({}) :diary
            %{} 'TestEntry (:name |rejects-non-tag-branch-keys)
              :code $ quote $ assert= |rejected
                try
                  do
                    checked-child-states
                      {} $ :diary $ {} (|wrong |value)
                      , :diary
                    , |accepted
                  fn (error) |rejected
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states store)
            decorate-defcomp
              extract-effects-list :comp-container $ match store
                (:initial)
                  assert-type (comp-offline :initial) respo.schema/ChildNode
                (:offline _)
                  assert-type (comp-offline :offline) respo.schema/ChildNode
                (:online store-map)
                  let
                      store-typed $ :store store-map
                      session $ :session store-typed
                      router $ :router store-typed
                      router-data $ :data router
                      diary $ .unwrap-or (:diary store-typed) schema/diary
                      user $ .unwrap-or (:user store-typed)
                        schema/ClientUser :name | :id | :nickname | :avatar None
                      main-view $ if (:logged-in? store-typed)
                        match (:name router)
                          :home $ let
                              overview $ match router-data
                                (:overview m) m
                                _ $ {}
                            assert-type
                              comp-month (:today store-typed) (:cursor session) diary overview
                              , respo.schema/ChildNode
                          :data $ let
                              personal $ match router-data
                                (:personal-data m) m
                                _ $ {}
                            assert-type (comp-data-gather personal) respo.schema/ChildNode
                          :diary $ assert-type
                            comp-diary (checked-child-states states :diary) (:cursor session) diary
                            , respo.schema/ChildNode
                          :profile $ let
                              members $ match router-data
                                (:members m) m
                                _ $ {}
                            assert-type (comp-profile user members) respo.schema/ChildNode
                          _ $ assert-type
                            <> $ str router
                            , respo.schema/ChildNode
                        assert-type (comp-login states) respo.schema/ChildNode
                    assert-type
                      div
                        {} $ :class-name $ str-spaced css/preset css/global css/fullscreen css/row
                        comp-navigation (:logged-in? store-typed) (:count store-typed)
                        , main-view
                          comp-status-color $ :color store-typed
                          respo.core/show dev? $ comp-inspect |Store store-typed $ {} (:bottom 0) (:left 0) (:max-width |100%)
                          comp-messages
                            to-respo-messages $ :messages session
                            {}
                            fn (info d!)
                              hint-fn $ Fn (Map Tag respo-message.schema/MessageField)
                                Fn schema/ClientOp $ -> Unit
                                -> Unit
                              match
                                get (:messages session) (message-id-of info)
                                (:some message)
                                  d! $ app.schema/ClientOp :session/remove-message message
                                (:none) &unit
                          respo.core/show dev? $ comp-reel (:reel-length store-typed) ({})
                      , respo.schema/ChildNode
              , |comp-container
          :examples $ []
          :schema $ quote $ Fn respo.schema/States app.client/StorePayload (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline (state)
            div
              {} $ :class-name $ str-spaced css/global css/fullscreen css/center
              span
                {}
                  :style $ {} $ :cursor :pointer
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :effect/connect
                <>
                  if (= state :offline) "|Socket broken! Click to retry." |Loading...
                  {} (:font-family ui/font-fancy) (:font-weight 100) (:font-size 32)
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component)
        'comp-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status-color (color)
            div $ {} (:class-name css-status-color)
              :style $ {} $ :background-color color
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'css-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-status-color
            {}
              |$0 $ {} (:width 16) (:height 16) (:position :absolute) (:top 16) (:right 16) (:border-radius |8px) (:opacity 0.8) (:transition-duration |240ms)
              |$0:hover $ {} $ :transform "|scale(1.1)"
          :examples $ []
          :schema $ quote String
        'message-id-of $ %{} 'CodeEntry
          :doc "|Read the String id of a toast message rendered by respo-message."
          :code $ quote $ defn message-id-of (info)
            match (&map:get info :id)
              (:some raw)
                match (try-decode-map-as raw String)
                  (:ok id) id
                  (:err _) (raise "|expected message id as a String")
              (:none) (raise "|expected message id as a String")
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> String) (:generics V)
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :examples $ []
          :schema $ quote $ Map Tag String
        'to-respo-messages $ %{} 'CodeEntry
          :doc "|Convert typed session messages to the map contract expected by respo-message."
          :code $ quote $ defn to-respo-messages (messages)
            filter-map-kv messages $ fn (id message)
              MapEntryDecision :keep id $ {}
                :id $ :id message
                :text $ :text message
          :examples $ []
          :schema $ quote $ Fn (Map String schema/Message)
            -> $ Map String $ Map Tag String
          :tests $ [] $ %{} 'TestEntry (:name |converts-typed-toast-messages)
            :code $ quote $ let
                messages $ {} $ |message-1
                  %{} schema/Message (:id |message-1) (:text |Hello)
                rendered $ to-respo-messages messages
                message $ .unwrap $ &map:get rendered |message-1
              do
                assert |toast-is-map $ map? message
                assert= |message-1 $ .unwrap $ &map:get message :id
                assert= |Hello $ .unwrap $ &map:get message :text
            :tags $ #{} :regression
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            hsl.core :refer $ hsl
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.core :refer $ defcomp <> >> div span button decorate-defcomp extract-effects-list
            respo.css :refer $ defstyle
            respo.comp.inspect :refer $ comp-inspect
            respo.comp.space :refer $ =<
            app.comp.navigation :refer $ comp-navigation
            app.comp.profile :refer $ comp-profile
            app.comp.login :refer $ comp-login
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            app.schema :as schema
            app.comp.month :refer $ comp-month
            app.comp.diary :refer $ comp-diary
            app.comp.data-gather :refer $ comp-data-gather
    'app.comp.data-gather $ %{} 'FileEntry
      :defs $ {} $ 'comp-data-gather
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-data-gather (diaries)
            div
              {}
                :class-name $ str-spaced css/expand css/column
                :style $ {} (:padding 16)
                  :color $ hsl 0 0 80
              textarea $ {}
                :class-name $ str-spaced css/expand css/textarea
                :value $ format-cirru-edn $ &map:to-list diaries
                :style $ {} (:width |auto) (:height 400) (:font-family ui/font-code) (:white-space :pre)
              div
                {} $ :style $ {} (:padding "|16px 0")
                button $ {} (:class-name css/button-primary) (:inner-text |Copy)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    let
                        copy-text! $ js-cast copy! $ Fn String (-> Unit) (:features :js-ffi)
                      copy-text! $ format-cirru-edn $ &map:to-list diaries
                    , &unit
          :examples $ []
          :schema $ quote $ Fn (Map String V) (-> respo.schema/Component) (:generics V) (:features :js-ffi)
          :tags $ #{} :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.data-gather
          :require
            respo-ui.core :refer $ hsl
            respo-ui.css :as css
            respo-ui.core :as ui
            respo.comp.space :refer $ =<
            respo.core :refer $ defcomp <> list-> span div a textarea button
            |copy-to-clipboard :default copy!
    'app.comp.diary $ %{} 'FileEntry
      :defs $ {}
        'as-diary-editor-state $ %{} 'CodeEntry (:doc "|按 Struct 来源校验日记编辑组件状态。")
          :code $ quote $ defn as-diary-editor-state (value)
            match (try-decode-map-as value schema/DiaryEditorState)
              (:ok state) state
              (:err _) (raise "|expected DiaryEditorState in component states")
          :examples $ []
          :schema $ quote $ Fn Input (-> schema/DiaryEditorState) (:generics Input) (:open :decode)
        'comp-diary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-diary (states date-info diary)
            let
                date $ format-to-date date-info
                cursor $ decode-map-as
                  .unwrap-or (&map:get states :cursor) ([])
                  List app.schema/ClientStateKey
                initial-state $ schema/DiaryEditorState :text $ :text diary
                state $ match (&map:get states :data)
                  (:some original-state)
                    match (try-decode-map-as original-state schema/DiaryEditorState)
                      (:ok typed) typed
                      (:err _) initial-state
                  (:none) initial-state
              div
                {}
                  :class-name $ str-spaced css/row css/flex
                  :style $ {} (:padding "|32px 80px") (:overflow :auto)
                div
                  {} $ :class-name css/expand
                  div
                    {} $ :style $ {} (:flex-shrink 0)
                    <> date $ str-spaced css/font-fancy style-date-preview
                  space-y 8
                  comp-records states diary date
                space-x 32
                div
                  {}
                    :class-name $ str-spaced css/flex css/column
                    :style $ {} $ :flex 2
                  div
                    {} (:class-name css/row-parted)
                      :style $ {} $ :height 40
                    div
                      {} $ :class-name css/row-middle
                      <> "|Short review" $ {} (:font-size 20) (:font-family ui/font-fancy)
                        :color $ hsl 0 0 80
                    div
                      {} $ :class-name css/row-middle
                      respo.core/show
                        and
                          blank? $ :food diary
                          blank? $ :sleep diary
                          blank? $ :pains diary
                        button $ {} (:class-name css/button) (:inner-text "|Like last day")
                          :style $ {} $ :margin-left 16
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn schema/ClientOp $ -> Unit
                              -> Unit
                            d! $ app.schema/ClientOp :diary/copy-yesterday $ app.schema/CopyYesterday :date-info date-info
                      respo.core/show
                        not= (:text diary) (:text state)
                        button $ {} (:class-name css/button-primary) (:inner-text |Save)
                          :style $ {} $ :margin-left 16
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn schema/ClientOp $ -> Unit
                              -> Unit
                            when
                              not $ blank? $ :text state
                              d! $ app.schema/ClientOp :diary/add-one $ app.schema/Diary :food (:food diary) :sleep (:sleep diary) :mood (:mood diary) :place (:place diary) :highlight (:highlight diary) :met (:met diary) :exercise (:exercise diary) :pains (:pains diary) :text (:text state) :date (Some date) :time (:time diary)
                              d! $ app.schema/ClientOp :states cursor None
                              let
                                  lost-copy |diary-lost-copy
                                js/localStorage.setItem lost-copy $ :text state
                                js/console.info "|Latest diary saved to" $ to-lispy-string lost-copy
                            , &unit
                      respo.core/show
                        not= (:text diary) (:text state)
                        a
                          {} (:class-name css/link)
                            :style $ {} $ :margin-left 16
                            :on-click $ fn (e d!)
                              hint-fn $ Fn respo.schema/RespoEvent
                                Fn schema/ClientOp $ -> Unit
                                -> Unit
                              d! $ app.schema/ClientOp :states cursor None
                          <> |Reset
                  textarea $ {}
                    :value $ :text state
                    :placeholder "|Some diary"
                    :class-name $ str-spaced css/flex css/textarea
                    :style $ {} (:min-height 320) (:flex-shrink 0)
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      d! $ app.schema/ClientOp :states cursor $ assoc state :text
                        decode-map-as (:value e) 'String
          :examples $ []
          :schema $ quote $ Fn respo.schema/States app.util/DateInfo schema/Diary (-> respo.schema/Component) (:features :io :js-ffi :state)
          :tags $ #{} :js-ffi
        'comp-guide $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-guide (text)
            div
              {} $ :class-name css-guide
              <> text
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'comp-records $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-records (states diary date)
            div
              {} $ :style $ {} (:flex-shrink 0)
              let
                  plugin $ use-prompt-with (>> states :food)
                    {} (:text "|What have you eaten:")
                      :initial $ :food diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} $ :class-name css-record-layout
                  comp-guide "|What did you eat?"
                  render-content (:food diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :food :date date :data data
                  .render plugin
              let
                  plugin $ use-prompt-with (>> states :sleep)
                    {} (:text "|How did you sleep:")
                      :initial $ :sleep diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} $ :class-name css-record-layout
                  comp-guide "|How did you sleep?"
                  render-content (:sleep diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :sleep :date date :data data
                  .render plugin
              let
                  plugin $ use-prompt-with (>> states :mood)
                    {} (:text "|What's the feelings today:")
                      :initial $ :mood diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} (:class-name css-record-layout)
                    :style $ merge $ {} (:align-items :start)
                  comp-guide "|How you feel?"
                  render-content (:mood diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :mood :date date :data data
                  .render plugin
              let
                  plugin $ use-prompt-with (>> states :place)
                    {} (:text "|Where have you been today:")
                      :initial $ :place diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} (:class-name css-record-layout)
                    :style $ {} $ :align-items :center
                  comp-guide "|Where you went?"
                  render-content (:place diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :place :date date :data data
                  .render plugin
              let
                  plugin $ use-prompt-with (>> states :highlight)
                    {} (:text "|Highlights of this day:")
                      :initial $ :highlight diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} (:class-name css-record-layout)
                    :style $ {} $ :align-items :center
                  comp-guide "|What's the highlights?"
                  render-content (:highlight diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :highlight :date date :data data
                  .render plugin
              let
                  plugin $ use-prompt-with (>> states :met)
                    {} (:text "|Met with people:")
                      :initial $ :met diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} (:class-name css-record-layout)
                    :style $ {} $ :align-items :center
                  comp-guide "|People met?"
                  render-content (:met diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :met :date date :data data
                  .render plugin
              let
                  plugin $ use-prompt-with (>> states :exercise)
                    {} (:text "|Performed exercises:")
                      :initial $ :exercise diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} (:class-name css-record-layout)
                    :style $ {} $ :align-items :center
                  comp-guide |Exercises?
                  render-content (:exercise diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :exercise :date date :data data
                  .render plugin
              let
                  plugin $ use-prompt-with (>> states :pains)
                    {} (:text |Pains:)
                      :initial $ :pains diary
                    fn (cursor state) (schema/ClientOp :states cursor state)
                div
                  {} (:class-name css-record-layout)
                    :style $ {} $ :align-items :center
                  comp-guide |Pains?
                  render-content (:pains diary)
                    fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      .show plugin d! $ fn (data)
                        hint-fn $ Fn String $ -> Unit
                        d! $ app.schema/ClientOp :diary/change $ app.schema/DiaryChange :field :pains :date date :data data
                  .render plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States schema/Diary String (-> respo.schema/Component) (:features :io :state)
        'css-guide $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-guide
            {} $ |$0 $ {}
              :color $ hsl 0 0 60
              :margin-right 32
              :min-width 160
              :text-align :left
          :examples $ []
          :schema $ quote String
        'css-record-layout $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-record-layout
            {} $ |$0 $ {} (:margin-bottom 20)
          :examples $ []
          :schema $ quote String
        'render-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-content (x on-click)
            span
              {}
                :style $ {} (:margin-left 24) (:cursor :pointer)
                :on-click on-click
              if (blank? x)
                assert-type (comp-empty) respo.schema/ChildNode
                assert-type (<> x) respo.schema/ChildNode
          :examples $ []
          :schema $ quote $ Fn String
            Fn respo.schema/RespoEvent
              Fn schema/ClientOp $ -> Unit
              -> Unit
            -> respo.schema/Element
        'style-date-preview $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-date-preview
            {} $ |& $ {} (:font-size 32) (:font-weight 100)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.diary
          :require
            respo.core :refer $ defcomp <> div input button >> span textarea a
            respo.css :refer $ defstyle
            respo-ui.core :refer $ hsl
            respo-ui.css :as css
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            app.schema :as schema
            app.style :as style
            app.config :as config
            app.util :refer $ format-to-date
            app.comp.empty :refer $ comp-empty
            clojure.string :as string
            respo-alerts.core :refer $ use-prompt-with
    'app.comp.empty $ %{} 'FileEntry
      :defs $ {} $ 'comp-empty
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-empty ()
            div
              {} $ :style $ {} (:display :inline-block)
                :color $ hsl 0 0 80
              <> |Empty
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.empty
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.comp.space :refer $ =<
            respo.core :refer $ defcomp <> list-> span div a
    'app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'as-login-state $ %{} 'CodeEntry (:doc "|按 Struct 来源校验登录组件状态。")
          :code $ quote $ defn as-login-state (value)
            match (try-decode-map-as value schema/LoginState)
              (:ok state) state
              (:err _) (raise "|expected LoginState in component states")
          :examples $ []
          :schema $ quote $ Fn Input (-> schema/LoginState) (:generics Input) (:open :decode)
        'comp-login $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-login (states)
            let
                cursor $ decode-map-as
                  .unwrap-or (&map:get states :cursor) ([])
                  List app.schema/ClientStateKey
                state $ match (&map:get states :data)
                  (:some value) (as-login-state value)
                  (:none) initial-state
              div
                {} $ :class-name $ str-spaced css/flex css/center
                div
                  {} (:class-name css/column)
                    :style $ {} $ :align-items :center
                  div ({}) (<> "|Very tiny app for adding diaries.")
                  space-y 16
                  div ({})
                    div ({})
                      input $ {} (:placeholder |Username) (:class-name css/input)
                        :value $ :username state
                        :on-input $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn schema/ClientOp $ -> Unit
                            -> Unit
                          d! $ app.schema/ClientOp :states cursor $ assoc state :username
                            decode-map-as (:value e) 'String
                    space-y 8
                    div ({})
                      input $ {} (:placeholder |Password) (:class-name css/input)
                        :value $ :password state
                        :on-input $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn schema/ClientOp $ -> Unit
                            -> Unit
                          d! $ app.schema/ClientOp :states cursor $ assoc state :password
                            decode-map-as (:value e) 'String
                  space-y 8
                  div
                    {} $ :style $ {} (:text-align :right)
                    span $ {} (:inner-text "|Sign up") (:class-name css/link)
                      :on-click $ on-submit (:username state) (:password state) true
                    space-x 8
                    span $ {} (:inner-text "|Log in") (:class-name css/link)
                      :on-click $ on-submit (:username state) (:password state) false
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component)
        'initial-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-state (schema/LoginState :username | :password |)
          :examples $ []
          :schema $ quote schema/LoginState
          :tests $ [] $ %{} 'TestEntry (:name |keeps-nominal-empty-credentials)
            :code $ quote $ do (assert-type initial-state schema/LoginState)
              assert= | $ :username initial-state
              assert= | $ :password initial-state
              assert= initial-state $ schema/LoginState :username | :password |
            :tags $ #{} :component-state :unit
        'on-submit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-submit (username password signup?)
            fn (_event dispatch!)
              hint-fn $ Fn respo.schema/RespoEvent
                Fn schema/ClientOp $ -> Unit
                -> Unit
              dispatch! $ if signup?
                schema/ClientOp :user/sign-up $ [] username password
                schema/ClientOp :user/log-in $ [] username password
              js/localStorage.setItem (:storage-key config/site)
                format-cirru-edn $ [] username password
              , &unit
          :examples $ []
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn schema/ClientOp $ -> Unit
              -> Unit
            :features :js-ffi
          :tags $ #{} :js-ffi
          :tests $ []
            %{} 'TestEntry (:name |typed-login-callback-delivers-client-op)
              :code $ quote $ let
                  recorded $ ref |
                  deliver $ fn (op)
                    hint-fn $ Fn schema/ClientOp $ -> Unit
                    reset! recorded $ format-cirru-edn op
                    , &unit
                  handler $ on-submit |fixture-user |fixture-password false
                  event $
                    fn ()
                      hint-fn $ Fn (-> respo.schema/RespoEvent) (:features :js-ffi)
                      respo.util.format/event->edn $ js-cast (calcit.js/new js/Event |click) 'respo.dom/DomEvent
                  result $ handler event deliver
                assert= &unit result
                assert=
                  format-cirru-edn $ schema/ClientOp :user/log-in $ [] |fixture-user |fixture-password
                  , @recorded
              :tags $ #{} :browser-login-contract
            %{} 'TestEntry (:name |typed-signup-callback-delivers-client-op)
              :code $ quote $ let
                  recorded $ ref |
                  deliver $ fn (op)
                    hint-fn $ Fn schema/ClientOp $ -> Unit
                    reset! recorded $ format-cirru-edn op
                    , &unit
                  handler $ on-submit |fixture-user |fixture-password true
                  event $
                    fn ()
                      hint-fn $ Fn (-> respo.schema/RespoEvent) (:features :js-ffi)
                      respo.util.format/event->edn $ js-cast (calcit.js/new js/Event |click) 'respo.dom/DomEvent
                  result $ handler event deliver
                assert= &unit result
                assert=
                  format-cirru-edn $ schema/ClientOp :user/sign-up $ [] |fixture-user |fixture-password
                  , @recorded
              :tags $ #{} :browser-login-contract
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.login
          :require
            respo.core :refer $ defcomp <> div input button span
            respo.css :refer $ defstyle
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            respo-ui.css :as css
            app.schema :as schema
            app.style :as style
            app.config :as config
    'app.comp.month $ %{} 'FileEntry
      :defs $ {}
        'HolidayEntry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct HolidayEntry
            :days $ Set String
            :name String
            :type Tag
          :examples $ []
          :schema $ quote StructDef
        'LuxonDateTime $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait LuxonDateTime (:weekday 'Number) (:year 'Number) (:month 'Number) (:day 'Number)
            .plus $ Fn app.comp.month/LuxonDateTime JsObject $ -> app.comp.month/LuxonDateTime
            .to-format $ Fn app.comp.month/LuxonDateTime String $ -> String
            .has-same? $ Fn app.comp.month/LuxonDateTime app.comp.month/LuxonDateTime String $ -> Bool
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:has-same? |hasSame) (:to-format |toFormat)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'LuxonFactory $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait LuxonFactory
            .from-object $ Fn app.comp.month/LuxonFactory JsObject $ -> app.comp.month/LuxonDateTime
            .from-millis $ Fn app.comp.month/LuxonFactory Number $ -> app.comp.month/LuxonDateTime
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:from-millis |fromMillis) (:from-object |fromObject)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'collect-special-days $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn collect-special-days (entries kind)
            let
                initial $ assert-type (#{}) (Set String)
              fold entries initial $ fn (days entry)
                if
                  = (:type entry) kind
                  .union days $ :days entry
                  , days
          :examples $ []
          :schema $ quote $ Fn (List HolidayEntry) Tag
            -> $ Set String
          :tests $ []
            %{} 'TestEntry (:name |empty-input-and-unmatched-kind)
              :code $ quote $ let
                  holiday $ HolidayEntry :name |fixture :type :holiday :days $ #{} |2026-01-01
                  empty-entries $ assert-type ([]) (List HolidayEntry)
                assert= 0 $ .len $ collect-special-days empty-entries :holiday
                assert= 0 $ .len $ collect-special-days ([] holiday) :workingday
              :tags $ #{} :holiday-fold-contract
            %{} 'TestEntry (:name |mixed-types-duplicates-and-empty-days)
              :code $ quote $ let
                  first-entry $ HolidayEntry :name |first :type :holiday :days $ #{} |2026-01-01 |2026-01-02
                  second-entry $ HolidayEntry :name |second :type :holiday :days $ #{} |2026-01-02 |2026-01-03
                  empty-entry $ HolidayEntry :name |empty :type :holiday :days $ #{}
                  working-entry $ HolidayEntry :name |working :type :workingday :days $ #{} |2026-01-04
                  entries $ [] first-entry second-entry empty-entry working-entry
                assert= (#{} |2026-01-01 |2026-01-02 |2026-01-03) (collect-special-days entries :holiday)
                assert= (#{} |2026-01-04) (collect-special-days entries :workingday)
                assert= 0 $ .len $ collect-special-days entries :unknown
              :tags $ #{} :holiday-fold-contract
        'comp-cell $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-cell (col row first-day today-info cursor overview)
            let
                offset $ + (* 7 col) row
                this-day $ first-day .plus $ js-object (:days offset)
                today $ luxon-from-map today-info
                cursor-month $ :month cursor
                cursor-day $ :day cursor
                same-month? $ = (this-day :month) cursor-month
                today? $ same-luxon-day? this-day today
                selected? $ and
                  = (this-day :month) cursor-month
                  = (this-day :day) cursor-day
                info-option $ &map:get overview $ this-day .to-format |yyyy-MM-dd
                has-info? $ match info-option
                  (:some _) true
                  (:none) false
                info $ .unwrap-or info-option $ {}
                preview-mood $ .unwrap-or (&map:get info :mood) |
                preview-highlight $ .unwrap-or (&map:get info :highlight) |
              div
                {}
                  :class-name $ str-spaced css-cell-size css/center css-day-cell
                  :style $ let
                      base-style $ {} $ :color
                        if same-month? (hsl 0 0 30) (hsl 0 0 80)
                      day-style $ cond
                        selected? $ -> base-style
                          assoc :background-color $ hsl 170 80 94
                          assoc :transform "|scale(1.1)"
                        today? $ assoc base-style :background-color $ hsl 30 80 97
                        true base-style
                    if (is-holiday? this-day)
                      assoc day-style :border-bottom $ str "|4px solid " $ hsl 200 80 80
                      , day-style
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/set-cursor $ app.util/DateInfo :year (this-day :year) :month (this-day :month) :day (this-day :day)
                div
                  {} (:class-name css/column)
                    :style $ {} $ :width |100%
                  <> (this-day .to-format |d)
                    decode-map-as
                      let
                          text-style $ {}
                            :font-size $ if
                              and (blank? preview-mood) (blank? preview-highlight)
                              , 20 16
                            :color $ hsl 0 0 60
                        if has-info? (assoc text-style :font-weight 500) text-style
                      Map Tag respo.schema/CssValue
                  <> preview-mood style-preview
                  <> preview-highlight style-preview
          :examples $ []
          :schema $ quote $ Fn Number Number LuxonDateTime app.util/DateInfo app.util/DateInfo
            Map String $ Map Tag String
            -> respo.schema/Component
            :features :js-ffi
        'comp-diary-preview $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-diary-preview (cursor-date diary)
            div
              {}
                :class-name $ str-spaced css/flex css/column
                :style $ {} (:padding "|16px 32px") (:height |100%)
              div
                {} (:class-name css/row)
                  :style $ {} (:align-items :center) (:flex-shrink 0)
                <> (cursor-date .to-format |yyyy-MM-dd) (str-spaced css/font-fancy style-date-main)
                space-x 8
                match (:time diary)
                  (:some millis)
                    <>
                      let
                          date $ luxon-from-millis millis
                        date .to-format "|(yyyy-MM-dd hh:mm)"
                      str-spaced css/font-fancy style-date-hint
                  (:none)
                    <> | $ str-spaced css/font-fancy style-date-hint
              comp-divider "|32px 0"
              respo.core/show
                .some? $ :time diary
                div
                  {}
                    :class-name $ str-spaced css/column css/flex
                    :style $ {} $ :overflow :auto
                  div ({})
                    <> $ :food diary
                  div ({})
                    <> $ :sleep diary
                  div ({})
                    <> $ :mood diary
                  div ({})
                    <> $ :place diary
                  div ({})
                    <> $ :highlight diary
                  div ({})
                    <> $ :met diary
                  div ({})
                    <> $ :exercise diary
                  div ({})
                    <> $ :pains diary
                  comp-divider "|32px 0"
                  div ({})
                    <> $ :text diary
                  comp-divider "|32px 0"
              space-y 16
              if
                .some? $ :time diary
                div ({})
                  button
                    {} (:class-name css/button)
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/ClientOp $ -> Unit
                          -> Unit
                        d! $ app.schema/ClientOp :router/change $ app.schema/Router :name :diary :data None
                    <> "|Edit diary"
                div ({})
                  button
                    {} (:class-name css/button-primary)
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/ClientOp $ -> Unit
                          -> Unit
                        d! $ app.schema/ClientOp :router/change $ app.schema/Router :name :diary :data None
                    <> "|Add diary"
          :examples $ []
          :schema $ quote $ Fn LuxonDateTime app.schema/Diary (-> respo.schema/Component) (:features :js-ffi)
        'comp-divider $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-divider (padding)
            div $ {} $ :style
              {}
                :background-color $ hsl 0 0 90
                :height 1
                :margin padding
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'comp-month $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-month (today cursor diary overview)
            let
                cursor-date $ luxon-from-map cursor
                month-1st $ luxon-from-map $ assoc cursor :day 1
                days-length $ get-days-by (:year cursor) (:month cursor)
                useful-days $ + days-length (month-1st :weekday) -1
                columns $ if
                  = 0 $ &number:rem useful-days 7
                  / useful-days 7
                  ceil $ / useful-days 7
                day-cell-1st $ month-1st .plus $ js-object
                  :days $ negate $ dec (month-1st :weekday)
              div
                {} $ :class-name $ str-spaced css/column css/expand
                div
                  {} $ :class-name $ str-spaced css/row css/expand
                  div
                    {} $ :style $ {} (:padding "|16px 8px") (:display :inline-block)
                    div
                      {} (:class-name css/row-parted)
                        :style $ {} $ :padding "|0 16px"
                      a
                        {} (:class-name css-month-switch)
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn app.schema/ClientOp $ -> Unit
                              -> Unit
                            on-change-month! cursor -1 d!
                        comp-i :chevron-left 16 $ hsl 200 80 70
                      <> (cursor-date .to-format |yyyy-MM) (str-spaced css/font-fancy style-month-header)
                      a
                        {} (:class-name css-month-switch)
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn app.schema/ClientOp $ -> Unit
                              -> Unit
                            on-change-month! cursor 1 d!
                        comp-i :chevron-right 16 $ hsl 200 80 70
                    comp-weekdays
                    list->
                      {} $ :class-name css/column
                      -> (range columns)
                        map $ fn (x)
                          [] x $ list->
                            {} $ :class-name css/row
                            -> (range 7)
                              map $ fn (y)
                                [] y $ comp-cell x y day-cell-1st today cursor overview
                  div $ {} $ :style
                    {} (:width 1)
                      :background-color $ hsl 0 0 90
                  comp-diary-preview cursor-date diary
                comp-month-footer
          :examples $ []
          :schema $ quote $ Fn app.util/DateInfo app.util/DateInfo app.schema/Diary
            Map String $ Map Tag String
            -> respo.schema/Component
            :features :js-ffi
        'comp-month-footer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn comp-month-footer ()
            div
              {} (:class-name css/row-middle)
                :style $ {} $ :border-top
                  str "|1px solid " $ hsl 0 0 90
              list->
                {} (:class-name css/row)
                  :style $ {} $ :padding "|0px 16px"
                -> (range 1 13)
                  map $ fn (n)
                    [] n $ span $ {} (:inner-text n)
                      :class-name $ str-spaced css/center css-month-entry
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/ClientOp $ -> Unit
                          -> Unit
                        d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year None :month (Some n) :day None
              div
                {} $ :class-name css/row-middle
                span $ {} (:inner-text |2026) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2026) :month None :day None
                span $ {} (:inner-text |2025) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2025) :month None :day None
                span $ {} (:inner-text |2024) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2024) :month None :day None
                span $ {} (:inner-text |2023) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2023) :month None :day None
                span $ {} (:inner-text |2022) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2022) :month None :day None
                span $ {} (:inner-text |2021) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2021) :month None :day None
                span $ {} (:inner-text |2020) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2020) :month None :day None
                span $ {} (:inner-text |2019) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2019) :month None :day None
                span $ {} (:inner-text |2018) (:class-name css-year-entry)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/ClientOp :session/merge-cursor $ app.schema/CursorPatch :year (Some 2018) :month None :day None
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Element)
        'comp-weekdays $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-weekdays ()
            list->
              {} $ :class-name $ str-spaced css/row style-week-header
              -> ([] |Mon |Tue |Wed |Thu |Fri |Sat |Sun)
                map $ fn (x)
                  [] x $ div
                    {} $ :class-name $ str-spaced css-cell-size css-week-note
                    <> x
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'css-cell-size $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-cell-size
            {} $ |$0 $ {} (:width 92) (:height 84) (:margin 6) (:vertical-align :middle) (:text-align :center)
          :examples $ []
          :schema $ quote String
        'css-day-cell $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-day-cell
            {}
              |$0 $ {} (:cursor :pointer) (:font-family ui/font-fancy) (:font-size 14) (:font-weight 300) (:position :relative) (:overflow :hidden) (:border-radius |16px) (:transition-duration |200ms)
                :border $ str "|1px solid " $ hsl 0 0 94
                :border-top-color :transparent
                :border-left-color :transparent
                :border-right-color :transparent
              |$0:hover $ {}
                :background-color $ hsl 0 0 98
                :transform "|scale(1.06)"
          :examples $ []
          :schema $ quote String
        'css-month-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-month-entry
            {} $ |$0 $ {} (:font-family ui/font-fancy) (:line-height |40px) (:width 40) (:font-size 16) (:font-weight 100) (:cursor :pointer)
          :examples $ []
          :schema $ quote String
        'css-month-switch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-month-switch
            {} $ |$0 $ {} (:width 40) (:text-align :center) (:cursor :pointer)
          :examples $ []
          :schema $ quote String
        'css-week-note $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-week-note
            {} $ |$0 $ {}
              :color $ hsl 0 0 80
              :font-family ui/font-fancy
              :height 32
              :line-height |32px
          :examples $ []
          :schema $ quote String
        'css-year-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-year-entry
            {} $ |$0 $ {} (:cursor :pointer) (:width 60) (:text-align :center)
          :examples $ []
          :schema $ quote String
        'inline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro inline (path)
            let
                full-path $ str |holidays/ path
              quasiquote $ include-text ~full-path
          :examples $ []
          :schema $ quote $ Macro Syntax
            -> $ Expr String
        'is-holiday? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn is-holiday? (day)
            let
                d $ day .to-format |yyyy-MM-dd
              cond
                  includes?
                    .unwrap $ get special-days :holiday
                    , d
                  , true
                (includes? (.unwrap (get special-days :workingday)) d)
                  , false
                true $ includes? (#{} 6 7) (day :weekday)
          :examples $ []
          :schema $ quote $ Fn LuxonDateTime (-> Bool) (:features :js-ffi)
          :tags $ #{} :js-ffi
          :tests $ [] $ %{} 'TestEntry
            :name |checked-holiday-map-lookup-preserves-classification
            :code $ quote $ do
              assert= true $ is-holiday? $ luxon-from-map (app.util/DateInfo :year 2026 :month 1 :day 1)
              assert= false $ is-holiday? $ luxon-from-map (app.util/DateInfo :year 2026 :month 2 :day 14)
              assert= true $ is-holiday? $ luxon-from-map (app.util/DateInfo :year 2026 :month 1 :day 10)
              assert= false $ is-holiday? $ luxon-from-map (app.util/DateInfo :year 2026 :month 1 :day 5)
            :tags $ #{} :browser-date-contract
        'luxon-from-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn luxon-from-map (date-info)
            js-cast
              .!fromObject DateTime $ calcit.js/to-js-data date-info
              , 'app.comp.month/LuxonDateTime
          :examples $ []
          :schema $ quote $ Fn app.util/DateInfo (-> LuxonDateTime) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |checked-luxon-map-keeps-method-dispatch)
            :code $ quote $ assert= |2024-01-01
              (luxon-from-map (app.util/DateInfo :year 2024 :month 1 :day 1))
                , .to-format |yyyy-MM-dd
            :tags $ #{} :browser-date-contract
        'luxon-from-millis $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn luxon-from-millis (timestamp)
            js-cast (.!fromMillis DateTime timestamp) 'app.comp.month/LuxonDateTime
          :examples $ []
          :schema $ quote $ Fn Number (-> LuxonDateTime) (:features :js-ffi)
          :tags $ #{} :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |checked-luxon-millis-keeps-method-dispatch)
            :code $ quote $ assert= |2024-01-01
              (luxon-from-millis 1704067200000) .to-format |yyyy-MM-dd
            :tags $ #{} :browser-date-contract
        'on-change-month! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-change-month! (cursor offset d!)
            let
                year $ :year cursor
                month $ :month cursor
                day $ :day cursor
                next-cursor $ cond
                    and (= month 1) (= offset -1)
                    app.util/DateInfo :year (- year 1) :month 12 :day day
                  (and (= month 12) (= offset 1))
                    app.util/DateInfo :year (+ year 1) :month 1 :day day
                  true $ let
                      next-month $ + month offset
                      count-days $ get-days-by year next-month
                    app.util/DateInfo :year year :month next-month :day $ if (< count-days day) count-days day
              d! $ app.schema/ClientOp :session/set-cursor next-cursor
          :examples $ []
          :schema $ quote $ Fn app.util/DateInfo Number
            Fn app.schema/ClientOp $ -> Unit
            -> Unit
          :tests $ []
            %{} 'TestEntry (:name |previous-year)
              :code $ quote $ let
                  calls $ ref 0
                  dispatch! $ fn (op)
                    hint-fn $ Fn app.schema/ClientOp $ -> Unit
                    assert=
                      app.schema/ClientOp :session/set-cursor $ app.util/DateInfo :year 2023 :month 12 :day 15
                      app.schema/decode-client-dispatch-op op
                    swap! calls inc
                    , &unit
                assert= &unit $ on-change-month! (app.util/DateInfo :year 2024 :month 1 :day 15) -1 dispatch!
                assert= 1 @calls
            %{} 'TestEntry (:name |next-year)
              :code $ quote $ let
                  calls $ ref 0
                  dispatch! $ fn (op)
                    hint-fn $ Fn app.schema/ClientOp $ -> Unit
                    assert=
                      app.schema/ClientOp :session/set-cursor $ app.util/DateInfo :year 2025 :month 1 :day 15
                      app.schema/decode-client-dispatch-op op
                    swap! calls inc
                    , &unit
                assert= &unit $ on-change-month! (app.util/DateInfo :year 2024 :month 12 :day 15) 1 dispatch!
                assert= 1 @calls
            %{} 'TestEntry (:name |leap-month-clamps-day)
              :code $ quote $ let
                  calls $ ref 0
                  dispatch! $ fn (op)
                    hint-fn $ Fn app.schema/ClientOp $ -> Unit
                    assert=
                      app.schema/ClientOp :session/set-cursor $ app.util/DateInfo :year 2024 :month 2 :day 29
                      app.schema/decode-client-dispatch-op op
                    swap! calls inc
                    , &unit
                assert= &unit $ on-change-month! (app.util/DateInfo :year 2024 :month 1 :day 31) 1 dispatch!
                assert= 1 @calls
            %{} 'TestEntry (:name |ordinary-month-preserves-day)
              :code $ quote $ let
                  calls $ ref 0
                  dispatch! $ fn (op)
                    hint-fn $ Fn app.schema/ClientOp $ -> Unit
                    assert=
                      app.schema/ClientOp :session/set-cursor $ app.util/DateInfo :year 2024 :month 6 :day 12
                      app.schema/decode-client-dispatch-op op
                    swap! calls inc
                    , &unit
                assert= &unit $ on-change-month! (app.util/DateInfo :year 2024 :month 5 :day 12) 1 dispatch!
                assert= 1 @calls
        'parse-holidays $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-holidays (text)
            match (edn:parse text)
              (:ok edn-val)
                match edn-val
                  (:list items)
                    map items $ fn (item)
                      hint-fn $ Fn EdnValue $ -> HolidayEntry
                      match item
                        (:map m)
                          let
                              days $ match
                                &map:get m $ EdnValue :tag |days
                                (:some dv)
                                  match dv
                                    (:set ds)
                                      foldl (.to-list ds) (#{})
                                        fn (acc d)
                                          hint-fn $ Fn (Set String) EdnValue $ -> (Set String)
                                          match d
                                            (:string s) (include acc s)
                                            _ $ raise "|failed to decode holiday data: expected string day"
                                    _ $ raise "|failed to decode holiday data: expected set for :days"
                                (:none) (raise "|failed to decode holiday data: missing :days")
                              name $ match
                                &map:get m $ EdnValue :tag |name
                                (:some nv)
                                  match nv
                                    (:string s) s
                                    _ $ raise "|failed to decode holiday data: expected string for :name"
                                (:none) (raise "|failed to decode holiday data: missing :name")
                              kind $ match
                                &map:get m $ EdnValue :tag |type
                                (:some tv)
                                  match tv
                                    (:tag t) (to-tag t)
                                    _ $ raise "|failed to decode holiday data: expected tag for :type"
                                (:none) (raise "|failed to decode holiday data: missing :type")
                            HolidayEntry :days days :name name :type kind
                        _ $ raise "|failed to decode holiday data: expected map"
                  _ $ raise "|failed to decode holiday data: expected list"
              (:err message)
                raise $ str-spaced |failed |to |parse |holiday |data: message
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List HolidayEntry
          :tests $ [] $ %{} 'TestEntry (:name |decodes-legacy-holiday-maps)
            :code $ quote $ do
              is= 12 $ .len $ parse-holidays (inline |2018.cirru)
              is= 13 $ .len $ parse-holidays (inline |2019.cirru)
              is= 13 $ .len $ parse-holidays (inline |2020.cirru)
              is= 14 $ .len $ parse-holidays (inline |2021.cirru)
              is= 13 $ .len $ parse-holidays (inline |2026.cirru)
            :tags $ #{} :regression
        'same-luxon-day? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn same-luxon-day? (a b)
            and (a .has-same? b |month) (a .has-same? b |day)
          :examples $ []
          :schema $ quote $ Fn LuxonDateTime LuxonDateTime (-> Bool) (:features :js-ffi)
          :tags $ #{} :js-ffi
        'special-days $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def special-days
            let
                data $ concat
                  parse-holidays $ inline |2018.cirru
                  parse-holidays $ inline |2019.cirru
                  parse-holidays $ inline |2020.cirru
                  parse-holidays $ inline |2021.cirru
                  parse-holidays $ inline |2026.cirru
              {}
                :workingday $ collect-special-days data :workingday
                :holiday $ collect-special-days data :holiday
          :examples $ []
          :schema $ quote $ Map Tag (Set String)
        'style-date-hint $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-date-hint
            {} $ |& $ {} (:font-size 12) (:font-weight 100)
              :color $ hsl 0 0 72
          :examples $ []
          :schema $ quote String
        'style-date-main $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-date-main
            {} $ |& $ {} (:font-size 16) (:font-weight 300)
          :examples $ []
          :schema $ quote String
        'style-month-header $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-month-header
            {} $ |& $ {} (:font-size 16) (:font-weight 300)
          :examples $ []
          :schema $ quote String
        'style-preview $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-preview
            {} $ |& $ {} (:font-size 12) (:white-space :nowrap) (:text-overflow :ellipsis) (:display :inline-block) (:overflow :hidden) (:width |100%)
          :examples $ []
          :schema $ quote String
        'style-week-header $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-week-header
            {} $ |& $ {}
              :border-bottom $ str "|1px solid " $ hsl 0 0 94
              :border-top $ str "|1px solid " $ hsl 0 0 94
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.month
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp <> list-> span div a button
            respo.css :refer $ defstyle
            |luxon :refer $ DateTime
            app.util :refer $ get-days-by same-day?
            app.comp.empty :refer $ comp-empty
            feather.core :refer $ comp-i
            calcit.test :refer $ is=
    'app.comp.navigation $ %{} 'FileEntry
      :defs $ {}
        'NavEvent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion NavEvent respo.schema/RespoEvent (Map Tag String)
          :examples $ []
          :schema $ quote UnionDef
        'comp-navigation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navigation (logged-in? count-members)
            div
              {} $ :class-name $ str-spaced css/column-parted css-nav
              div
                {} $ :class-name css/column
                span $ {} (:inner-text |Diary)
                  :style $ {} $ :cursor :pointer
                  :on-click $ on-navigate :home
              div ({})
                span $ {} (:inner-text |Data)
                  :style $ {} (:cursor :pointer) (:margin-bottom 16) (:display :inline-block)
                  :on-click $ on-navigate :data
                div
                  {}
                    :style $ {} $ :cursor |pointer
                    :on-click $ on-navigate :profile
                  <> $ if logged-in? |Me |Guest
                  space-x 8
                  <> $ str count-members
          :examples $ []
          :schema $ quote $ Fn Bool Number (-> respo.schema/Component)
        'css-nav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav
            {} $ |$0 $ {} (:width 64) (:padding "|16px 0") (:font-size 16)
              :border-right $ str "|1px solid " $ hsl 0 0 0 (Some 0.05)
              :font-family ui/font-fancy
              :align-items :center
              :background-color $ hsl 0 0 97
          :examples $ []
          :schema $ quote String
        'on-navigate $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-navigate (route)
            fn (event dispatch!)
              hint-fn $ Fn NavEvent
                Fn app.schema/ClientOp $ -> Unit
                -> Unit
              dispatch! $ app.schema/ClientOp :router/change $ app.schema/Router :name route :data None
          :examples $ []
          :schema $ quote $ Fn Tag
            -> $ Fn NavEvent
              Fn app.schema/ClientOp $ -> Unit
              -> Unit
          :tests $ []
            %{} 'TestEntry (:name |dispatch-home-returns-unit-once)
              :code $ quote $ let
                  recorded $ ref |
                  calls $ ref 0
                  dispatch! $ fn (op)
                    hint-fn $ Fn app.schema/ClientOp $ -> Unit
                    reset! recorded $ format-cirru-edn op
                    swap! calls inc
                    , &unit
                  handler $ on-navigate :home
                assert= &unit $ handler ({}) dispatch!
                assert= 1 @calls
                assert=
                  format-cirru-edn $ app.schema/ClientOp :router/change $ app.schema/Router :name :home :data None
                  , @recorded
            %{} 'TestEntry (:name |dispatch-data-returns-unit-once)
              :code $ quote $ let
                  recorded $ ref |
                  calls $ ref 0
                  dispatch! $ fn (op)
                    hint-fn $ Fn app.schema/ClientOp $ -> Unit
                    reset! recorded $ format-cirru-edn op
                    swap! calls inc
                    , &unit
                  handler $ on-navigate :data
                assert= &unit $ handler ({}) dispatch!
                assert= 1 @calls
                assert=
                  format-cirru-edn $ app.schema/ClientOp :router/change $ app.schema/Router :name :data :data None
                  , @recorded
            %{} 'TestEntry (:name |dispatch-profile-returns-unit-once)
              :code $ quote $ let
                  recorded $ ref |
                  calls $ ref 0
                  dispatch! $ fn (op)
                    hint-fn $ Fn app.schema/ClientOp $ -> Unit
                    reset! recorded $ format-cirru-edn op
                    swap! calls inc
                    , &unit
                  handler $ on-navigate :profile
                assert= &unit $ handler ({}) dispatch!
                assert= 1 @calls
                assert=
                  format-cirru-edn $ app.schema/ClientOp :router/change $ app.schema/Router :name :profile :data None
                  , @recorded
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.navigation
          :require
            respo-ui.core :refer $ hsl
            respo.css :refer $ defstyle
            respo-ui.css :as css
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x
            respo.core :refer $ defcomp <> span div
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {}
        'comp-profile $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user members)
            div
              {} (:class-name css/flex)
                :style $ {} $ :padding 16
              div
                {} (:class-name css/font-fancy)
                  :style $ {} (:font-size 32) (:font-weight 100)
                <> $ str "|Hello! " $ :name user
              space-y 16
              div
                {} $ :class-name css/row
                <> |Members:
                space-x 8
                respo.core/keyed->
                  {} $ :class-name css/row
                  map-list-kv members $ fn (id nickname)
                    hint-fn $ Fn Number String $ -> respo.schema/ChildPair
                    respo.core/keyed-element id $ div
                      {} $ :class-name css-member-label
                      <> nickname
              space-y 48
              div ({})
                button
                  {} (:class-name css/button)
                    :style $ {} (:color :red) (:border-color :red)
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/ClientOp $ -> Unit
                        -> Unit
                      d! $ app.schema/ClientOp :user/log-out
                      js/localStorage.removeItem $ :storage-key config/site
                      , &unit
                  <> "|Log out"
          :examples $ []
          :schema $ quote $ Fn schema/ClientUser (Map Number String) (-> respo.schema/Component) (:features :js-ffi)
          :tags $ #{} :js-ffi
        'css-member-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-member-label
            {} $ |$0 $ {} (:padding "|0 8px")
              :border $ str "|1px solid " $ hsl 0 0 80
              :border-radius |16px
              :margin "|0 4px"
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            respo-ui.core :refer $ hsl
            respo-ui.css :as css
            app.schema :as schema
            respo-ui.core :as ui
            respo.css :refer $ defstyle
            respo.core :refer $ defcomp list-> button <> span div a
            respo.comp.space :refer $ space-x space-y
            app.config :as config
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'SiteConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SiteConfig (:port Number) (:title String) (:icon String) (:dev-ui String) (:release-ui String) (:cdn-url String) (:cdn-folder String) (:theme String) (:storage-key String) (:storage-file String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'resolve-port $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn resolve-port (maybe-port)
            match maybe-port
              (:some text)
                match (parse-float text)
                  (:ok port) port
                  (:err _) (raise "|expected a numeric server port")
              (:none) (:port site)
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> Number)
          :tests $ []
            %{} 'TestEntry (:name |uses-configured-default-when-port-is-absent)
              :code $ quote $ assert= (:port site) (resolve-port None)
            %{} 'TestEntry (:name |unwraps-valid-port-result)
              :code $ quote $ assert= 6001
                resolve-port $ Some |6001
            %{} 'TestEntry (:name |keeps-explicit-zero-port)
              :code $ quote $ assert= 0
                resolve-port $ Some |0
            %{} 'TestEntry (:name |rejects-invalid-port-text)
              :code $ quote $ each ([] | |oops |6001oops)
                fn (text)
                  assert= "|expected a numeric server port" $ try
                    do
                      resolve-port $ Some text
                      , |unexpected-success
                    fn (message) message
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            SiteConfig :port 11008 :title |Diary :icon |http://cdn.tiye.me/logo/topix.png :dev-ui |http://localhost:8100/main.css :release-ui |http://cdn.tiye.me/favored-fonts/main.css :cdn-url |http://cdn.tiye.me/diary/ :cdn-folder |tiye.me:cdn/diary :theme |#eeeeff :storage-key |diary :storage-file |storage.cirru
          :examples $ []
          :schema $ quote SiteConfig
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ClientOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ClientOp
            :states (List app.schema/ClientStateKey) app.schema/LocalStateValue
            :session/connect
            :session/disconnect
            :session/remove-message app.schema/Message
            :session/set-cursor app.util/DateInfo
            :session/merge-cursor app.schema/CursorPatch
            :user/log-in $ List String
            :user/sign-up $ List String
            :user/log-out
            :router/change app.schema/Router
            :diary/add-one app.schema/Diary
            :diary/change app.schema/DiaryChange
            :diary/copy-yesterday app.schema/CopyYesterday
            :today app.util/DateInfo
            :effect/persist
            :effect/ping
            :effect/pong
            :effect/connect
            :reel/reset
            :reel/merge
          :examples $ []
          :schema $ quote EnumDef
        'ClientRouter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientRouter (:name Tag) (:data app.schema/RouterData)
          :examples $ []
          :schema $ quote StructDef
        'ClientSnapshot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientSnapshot (:raw recollect.edn-diff/TwigVal) (:store app.schema/ClientStore)
          :examples $ []
          :schema $ quote StructDef
        'ClientStateKey $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ClientStateKey Tag String Number
          :examples $ []
          :schema $ quote UnionDef
        'ClientStore $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientStore (:logged-in? Bool) (:session app.schema/Session) (:reel-length Number) (:router app.schema/ClientRouter) (:today app.util/DateInfo) (:count Number) (:color String)
            :user $ Option app.schema/ClientUser
            :diary $ Option app.schema/Diary
          :examples $ []
          :schema $ quote StructDef
        'ClientUser $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientUser (:name String) (:id String) (:nickname String)
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'CopyYesterday $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CopyYesterday (:date-info app.util/DateInfo)
          :examples $ []
          :schema $ quote StructDef
        'CursorPatch $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CursorPatch
            :year $ Option Number
            :month $ Option Number
            :day $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'Database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Database
            :sessions $ Map Number app.schema/Session
            :users $ Map String app.schema/User
            :today app.util/DateInfo
          :examples $ []
          :schema $ quote StructDef
        'Diary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Diary (:food String) (:sleep String) (:mood String) (:place String) (:highlight String) (:met String) (:exercise String) (:pains String) (:text String)
            :date $ Option String
            :time $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'DiaryChange $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DiaryChange (:field Tag) (:date String) (:data String)
          :examples $ []
          :schema $ quote StructDef
        'DiaryEditorState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DiaryEditorState (:text String)
          :examples $ []
          :schema $ quote StructDef
        'LocalStateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion LocalStateValue Bool Number String Tag (Option app.schema/LocalStateValue) (List app.schema/LocalStateValue) (Map app.schema/ClientStateKey app.schema/LocalStateValue) app.schema/DiaryEditorState app.schema/LoginState
          :examples $ []
          :schema $ quote UnionDef
        'LoginState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LoginState (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'Message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Message (:id String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'Notification $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Notification (:id String) (:kind Tag) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op (:session/connect) (:session/disconnect) (:session/remove-message app.schema/Message) (:session/set-cursor app.util/DateInfo) (:session/merge-cursor app.schema/CursorPatch)
            :user/log-in $ List String
            :user/sign-up $ List String
            :user/log-out
            :router/change app.schema/Router
            :diary/add-one app.schema/Diary
            :diary/change app.schema/DiaryChange
            :diary/copy-yesterday app.schema/CopyYesterday
            :today app.util/DateInfo
            :effect/persist
            :effect/ping
            :effect/pong
            :effect/connect
            :reel/reset
            :reel/merge
          :examples $ []
          :schema $ quote EnumDef
        'Page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Page (:id String) (:title String)
            :time $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'PersonalField $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion PersonalField String (Option PersonalScalar)
          :examples $ []
          :schema $ quote UnionDef
        'PersonalScalar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion PersonalScalar String Number
          :examples $ []
          :schema $ quote UnionDef
        'Router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Router (:name Tag)
            :data $ Option $ Map Tag String
          :examples $ []
          :schema $ quote StructDef
        'RouterData $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum RouterData (:empty)
            :overview $ Map String $ Map Tag String
            :members $ Map Number String
            :personal-data $ Map String $ Map Tag PersonalField
          :examples $ []
          :schema $ quote EnumDef
        'Session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Session (:id Number) (:nickname String) (:router app.schema/Router)
            :messages $ Map String app.schema/Message
            :cursor app.util/DateInfo
            :user-id $ Option String
          :examples $ []
          :schema $ quote StructDef
        'User $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct User (:name String) (:id String) (:nickname String) (:password String)
            :diaries $ Map String app.schema/Diary
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'client-router->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn client-router->twig-val (r)
            TwigVal :map $ []
              twig-tag-entry |name $ TwigVal :tag $ to-string (:name r)
              twig-tag-entry |data $ router-data->twig-val $ :data r
          :examples $ []
          :schema $ quote $ Fn ClientRouter (-> TwigVal)
        'client-store->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn client-store->twig-val (store)
            TwigVal :map $ []
              twig-tag-entry |logged-in? $ TwigVal :bool $ :logged-in? store
              twig-tag-entry |session $ session->twig-val $ :session store
              twig-tag-entry |reel-length $ TwigVal :number $ :reel-length store
              twig-tag-entry |router $ client-router->twig-val $ :router store
              twig-tag-entry |today $ date-info->twig-val $ :today store
              twig-tag-entry |count $ TwigVal :number $ :count store
              twig-tag-entry |color $ TwigVal :string $ :color store
              twig-tag-entry |user $ match (:user store)
                (:none) (TwigVal :nil)
                (:some u) (client-user->twig-val u)
              twig-tag-entry |diary $ match (:diary store)
                (:none) (TwigVal :nil)
                (:some d) (diary->twig-val d)
          :examples $ []
          :schema $ quote $ Fn ClientStore (-> TwigVal)
        'client-user->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn client-user->twig-val (u)
            TwigVal :map $ []
              twig-tag-entry |name $ TwigVal :string $ :name u
              twig-tag-entry |id $ TwigVal :string $ :id u
              twig-tag-entry |nickname $ TwigVal :string $ :nickname u
              twig-tag-entry |avatar $ twig-opt-str $ :avatar u
          :examples $ []
          :schema $ quote $ Fn ClientUser (-> TwigVal)
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            Database :sessions ({}) :users ({}) :today $ app.util/DateInfo :year 2018 :month 6 :day 18
          :examples $ []
          :schema $ quote Database
        'date-info->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn date-info->twig-val (d)
            TwigVal :map $ []
              twig-tag-entry |year $ TwigVal :number $ :year d
              twig-tag-entry |month $ TwigVal :number $ :month d
              twig-tag-entry |day $ TwigVal :number $ :day d
          :examples $ []
          :schema $ quote $ Fn app.util/DateInfo (-> TwigVal)
        'decode-client-dispatch-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-client-dispatch-op (op)
            if (enum? op)
              match (enum-definition op)
                (:none)
                  match op
                    (:states cursor data)
                      if (list? cursor)
                        ClientOp :states
                          decode-map-as cursor $ List app.schema/ClientStateKey
                          decode-map-as data app.schema/LocalStateValue
                        raise |Invalid-local-state-cursor
                    _ $ raise |Expected-nominal-client-operation
                (:some definition)
                  if (identical? definition ClientOp)
                    match op
                      (:session/remove-message payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload Message)
                            (:ok typed) (ClientOp :session/remove-message typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      (:session/set-cursor payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload app.util/DateInfo)
                            (:ok typed) (ClientOp :session/set-cursor typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      (:session/merge-cursor payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload CursorPatch)
                            (:ok typed) (ClientOp :session/merge-cursor typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      (:router/change payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload Router)
                            (:ok typed) (ClientOp :router/change typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      (:diary/add-one payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload Diary)
                            (:ok typed) (ClientOp :diary/add-one typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      (:diary/change payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload DiaryChange)
                            (:ok typed) (ClientOp :diary/change typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      (:diary/copy-yesterday payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload CopyYesterday)
                            (:ok typed) (ClientOp :diary/copy-yesterday typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      (:today payload)
                        if (map? payload) (raise |Expected-client-operation-struct)
                          match (try-decode-map-as payload app.util/DateInfo)
                            (:ok typed) (ClientOp :today typed)
                            (:err _) (raise |Invalid-client-operation-payload)
                      _ $ decode-map-as op 'app.schema/ClientOp
                    raise |Expected-nominal-client-operation
              raise |Expected-client-operation
          :examples $ []
          :schema $ quote $ Fn Input (-> ClientOp) (:generics Input) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |nominal-operation-preserves-payload)
              :code $ quote $ let
                  op $ ClientOp :router/change $ Router :name :data :data None
                assert= op $ decode-client-dispatch-op op
            %{} 'TestEntry (:name |anonymous-local-states-only)
              :code $ quote $ let
                  op $ ClientOp :states ([] :form)
                    {} $ :text |draft
                assert= op $ decode-client-dispatch-op op
            %{} 'TestEntry (:name |reject-invalid-or-anonymous-business-operations)
              :code $ quote $ let
                  expect-rejected $ fn (value)
                    hint-fn $ Fn Input (-> Unit) (:generics Input)
                    assert= :rejected $ try
                      do (decode-client-dispatch-op value) :accepted
                      fn (message)
                        hint-fn $ Fn String $ -> Tag
                        , :rejected
                do (expect-rejected None) (expect-rejected :user/log-out)
                  expect-rejected $ Op :user/log-out
                  expect-rejected $ Op :session/set-cursor $ app.util/DateInfo :year 2024 :month 1 :day 1
            %{} 'TestEntry (:name |preserves-all-business-payload-families)
              :code $ quote $ each
                []
                  ClientOp :session/remove-message $ Message :id |one :text |notice
                  ClientOp :session/set-cursor $ app.util/DateInfo :year 2024 :month 2 :day 29
                  ClientOp :session/merge-cursor $ CursorPatch :year None :month (Some 3) :day None
                  ClientOp :router/change router
                  ClientOp :diary/add-one diary
                  ClientOp :diary/change $ DiaryChange :field :food :date |2024-02-29 :data |lunch
                  ClientOp :diary/copy-yesterday $ CopyYesterday :date-info $ app.util/DateInfo :year 2024 :month 2 :day 29
                  ClientOp :today $ app.util/DateInfo :year 2024 :month 2 :day 29
                  ClientOp :user/log-in $ [] |user |password
                  ClientOp :user/sign-up $ [] |user |password
                  ClientOp :user/log-out
                  ClientOp :effect/connect
                fn (op)
                  let
                      decoded $ decode-client-dispatch-op op
                    assert= true $ identical? ClientOp $ .unwrap (enum-definition decoded)
                    assert= op decoded
        'decode-client-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-client-store (raw)
            match (try-decode-client-store raw)
              (:ok store) store
              (:err reason) (raise reason)
          :examples $ []
          :schema $ quote $ Fn TwigVal (-> ClientStore)
          :tests $ [] $ %{} 'TestEntry (:name |decodes-twig-val-store)
            :code $ quote $ let
                today $ app.util/DateInfo :year 2026 :month 9 :day 29
                r $ ClientRouter :name :home :data $ RouterData :empty
                s $ Session :id 9 :nickname | :messages ({}) :router (Router :name :home :data None) :cursor today :user-id None
                expected $ ClientStore :logged-in? false :reel-length 0 :count 1 :color |#123456 :router r :today today :session s :user None :diary None
                raw $ client-store->twig-val expected
                decoded $ decode-client-store raw
              do (assert= expected decoded)
                assert= 9 $ :id $ :session decoded
        'diary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def diary
            Diary :date None :food | :sleep | :mood | :place | :highlight | :met | :exercise | :pains | :text | :time None
          :examples $ []
          :schema $ quote Diary
        'diary->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn diary->twig-val (d)
            TwigVal :map $ []
              twig-tag-entry |food $ TwigVal :string $ :food d
              twig-tag-entry |sleep $ TwigVal :string $ :sleep d
              twig-tag-entry |mood $ TwigVal :string $ :mood d
              twig-tag-entry |place $ TwigVal :string $ :place d
              twig-tag-entry |highlight $ TwigVal :string $ :highlight d
              twig-tag-entry |met $ TwigVal :string $ :met d
              twig-tag-entry |exercise $ TwigVal :string $ :exercise d
              twig-tag-entry |pains $ TwigVal :string $ :pains d
              twig-tag-entry |text $ TwigVal :string $ :text d
              twig-tag-entry |date $ twig-opt-str $ :date d
              twig-tag-entry |time $ match (:time d)
                (:none) (TwigVal :nil)
                (:some n) (TwigVal :number n)
          :examples $ []
          :schema $ quote $ Fn Diary (-> TwigVal)
        'message->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn message->twig-val (m)
            TwigVal :map $ []
              twig-tag-entry |id $ TwigVal :string $ :id m
              twig-tag-entry |text $ TwigVal :string $ :text m
          :examples $ []
          :schema $ quote $ Fn Message (-> TwigVal)
        'notification $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def notification (Notification :id | :kind :info :text |)
          :examples $ []
          :schema $ quote Notification
        'page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def page (Page :id | :title | :time None)
          :examples $ []
          :schema $ quote Page
        'personal-field->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn personal-field->twig-val (field)
            match field
              (String s) (TwigVal :string s)
              (Option opt)
                match opt
                  (:none) (TwigVal :nil)
                  (:some scalar)
                    match scalar
                      (String s) (TwigVal :string s)
                      (Number n) (TwigVal :number n)
          :examples $ []
          :schema $ quote $ Fn PersonalField (-> TwigVal)
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router (Router :name :home :data None)
          :examples $ []
          :schema $ quote Router
        'router->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn router->twig-val (r)
            TwigVal :map $ []
              twig-tag-entry |name $ TwigVal :tag $ to-string (:name r)
              twig-tag-entry |data $ match (:data r)
                (:none) (TwigVal :nil)
                (:some m)
                  TwigVal :map $ map-list-kv m $ fn (k v)
                    hint-fn $ Fn Tag String $ -> TwigEntry
                    TwigEntry :key
                      TwigKey :tag $ to-string k
                      , :val $ TwigVal :string v
          :examples $ []
          :schema $ quote $ Fn Router (-> TwigVal)
        'router-data->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn router-data->twig-val (rd)
            match rd
              (:empty) (TwigVal :nil)
              (:overview m)
                TwigVal :map $ map-list-kv m $ fn (date entry)
                  hint-fn $ Fn String (Map Tag String) (-> TwigEntry)
                  TwigEntry :key (TwigKey :string date) :val $ TwigVal :map $ map-list-kv entry
                    fn (k v)
                      hint-fn $ Fn Tag String $ -> TwigEntry
                      TwigEntry :key
                        TwigKey :tag $ to-string k
                        , :val $ TwigVal :string v
              (:members m)
                TwigVal :map $ map-list-kv m $ fn (sid nickname)
                  hint-fn $ Fn Number String $ -> TwigEntry
                  TwigEntry :key (TwigKey :number sid) :val $ TwigVal :string nickname
              (:personal-data m)
                TwigVal :map $ map-list-kv m $ fn (date entry)
                  hint-fn $ Fn String (Map Tag PersonalField) (-> TwigEntry)
                  TwigEntry :key (TwigKey :string date) :val $ TwigVal :map $ map-list-kv entry
                    fn (k v)
                      hint-fn $ Fn Tag PersonalField $ -> TwigEntry
                      TwigEntry :key
                        TwigKey :tag $ to-string k
                        , :val $ personal-field->twig-val v
          :examples $ []
          :schema $ quote $ Fn RouterData (-> TwigVal)
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            Session :user-id None :id 0 :nickname | :router router :messages ({}) :cursor $ get-native-today!
          :examples $ []
          :schema $ quote Session
        'session->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn session->twig-val (s)
            TwigVal :map $ []
              twig-tag-entry |id $ TwigVal :number $ :id s
              twig-tag-entry |nickname $ TwigVal :string $ :nickname s
              twig-tag-entry |router $ router->twig-val $ :router s
              twig-tag-entry |messages $ TwigVal :map $ map-list-kv (:messages s)
                fn (k m)
                  hint-fn $ Fn String Message $ -> TwigEntry
                  TwigEntry :key (TwigKey :string k) :val $ message->twig-val m
              twig-tag-entry |cursor $ date-info->twig-val $ :cursor s
              twig-tag-entry |user-id $ twig-opt-str $ :user-id s
          :examples $ []
          :schema $ quote $ Fn Session (-> TwigVal)
        'try-decode-client-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-decode-client-store (raw)
            match raw
              (:map entries)
                match (twig-req-bool entries |logged-in?)
                  (:err e) (Result :err e)
                  (:ok logged-in?)
                    match (twig-req-num entries |reel-length)
                      (:err e) (Result :err e)
                      (:ok reel-length)
                        match (twig-req-num entries |count)
                          (:err e) (Result :err e)
                          (:ok count)
                            match (twig-req-str entries |color)
                              (:err e) (Result :err e)
                              (:ok color)
                                match
                                  twig-map-find entries $ TwigKey :tag |session
                                  (:none) (Result :err |missing-session)
                                  (:some session-val)
                                    match (try-twig-val->session session-val)
                                      (:err e) (Result :err e)
                                      (:ok sess)
                                        match
                                          twig-map-find entries $ TwigKey :tag |router
                                          (:none) (Result :err |missing-router)
                                          (:some router-val)
                                            match (try-twig-val->client-router router-val)
                                              (:err e) (Result :err e)
                                              (:ok r)
                                                match
                                                  twig-map-find entries $ TwigKey :tag |today
                                                  (:none) (Result :err |missing-today)
                                                  (:some today-val)
                                                    match (try-twig-val->date-info today-val)
                                                      (:err e) (Result :err e)
                                                      (:ok td)
                                                        let
                                                            user-res $ match
                                                              twig-map-find entries $ TwigKey :tag |user
                                                              (:none) (Result :ok None)
                                                              (:some uval)
                                                                match uval
                                                                  (:nil) (Result :ok None)
                                                                  _ $ match (try-twig-val->client-user uval)
                                                                    (:err e) (Result :err e)
                                                                    (:ok u)
                                                                      Result :ok $ Some u
                                                            diary-res $ match
                                                              twig-map-find entries $ TwigKey :tag |diary
                                                              (:none) (Result :ok None)
                                                              (:some dval)
                                                                match dval
                                                                  (:nil) (Result :ok None)
                                                                  _ $ match (try-twig-val->diary dval)
                                                                    (:err e) (Result :err e)
                                                                    (:ok d)
                                                                      Result :ok $ Some d
                                                          match user-res
                                                            (:err e) (Result :err e)
                                                            (:ok uopt)
                                                              match diary-res
                                                                (:err e) (Result :err e)
                                                                (:ok dopt)
                                                                  Result :ok $ ClientStore :logged-in? logged-in? :session sess :reel-length reel-length :router r :today td :count count :color color :user uopt :diary dopt
              _ $ Result :err |expected-client-store-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result ClientStore String
          :tests $ [] $ %{} 'TestEntry (:name |rejects-incomplete-patches)
            :code $ quote $ match
              try-decode-client-store $ TwigVal :map $ []
                twig-tag-entry |logged-in? $ TwigVal :bool false
              (:ok _) (raise |incomplete-store-was-accepted)
              (:err reason)
                assert |reports-missing-color-or-session $ string? reason
        'try-decode-credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-decode-credentials (raw)
            match
              try-decode-map-as raw $ List String
              (:ok credentials)
                if
                  = 2 $ credentials .len
                  Result :ok credentials
                  Result :err |Invalid-credentials
              (:err _) (Result :err |Invalid-credentials)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Result (List String) String
            :generics Input
          :tests $ []
            %{} 'TestEntry (:name |accepts-exactly-two-strings)
              :code $ quote $ assert=
                Result :ok $ [] |fixture-user |fixture-password
                try-decode-credentials $ [] |fixture-user |fixture-password
              :tags $ #{} :regression
            %{} 'TestEntry (:name |rejects-shape-length-and-element-errors)
              :code $ quote $ do
                assert= (Result :err |Invalid-credentials) (try-decode-credentials None)
                assert= (Result :err |Invalid-credentials) (try-decode-credentials 42)
                assert= (Result :err |Invalid-credentials) (try-decode-credentials |fixture-password)
                assert= (Result :err |Invalid-credentials)
                  try-decode-credentials $ {}
                assert= (Result :err |Invalid-credentials)
                  try-decode-credentials $ []
                assert= (Result :err |Invalid-credentials)
                  try-decode-credentials $ [] |fixture-user
                assert= (Result :err |Invalid-credentials)
                  try-decode-credentials $ [] |fixture-user |fixture-password |extra
                assert= (Result :err |Invalid-credentials)
                  try-decode-credentials $ [] 42 |fixture-password
                assert= (Result :err |Invalid-credentials)
                  try-decode-credentials $ [] |fixture-user 42
              :tags $ #{} :regression
        'try-parse-credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-parse-credentials (text)
            match (edn:parse text)
              (:ok raw)
                match raw
                  (:list items)
                    if
                      = 2 $ .len items
                      match (&list:nth items 0)
                        (:string u)
                          match (&list:nth items 1)
                            (:string p)
                              Result :ok $ [] u p
                            _ $ Result :err |Invalid-credentials
                        _ $ Result :err |Invalid-credentials
                      Result :err |Invalid-credentials
                  _ $ Result :err |Invalid-credentials
              (:err _) (Result :err |Invalid-credentials)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result (List String) String
          :tests $ []
            %{} 'TestEntry (:name |preserves-valid-saved-credentials)
              :code $ quote $ assert=
                Result :ok $ [] |fixture-user |fixture-password
                try-parse-credentials $ format-cirru-edn $ [] |fixture-user |fixture-password
              :tags $ #{} :regression
            %{} 'TestEntry (:name |reports-sanitized-errors)
              :code $ quote $ each ([] |{ "|[] 42 |fixture-password" "|[] |fixture-user" "|{} (:password |fixture-password)")
                fn (text)
                  assert= (Result :err |Invalid-credentials) (try-parse-credentials text)
              :tags $ #{} :regression
        'try-twig-entries->tag-str-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-entries->tag-str-map (entries)
            let
                init $ Result :ok $ {}
              foldl entries init $ fn (acc entry)
                hint-fn $ Fn
                  Result (Map Tag String) String
                  , TwigEntry $ ->
                    Result (Map Tag String) String
                match acc
                  (:err e) (Result :err e)
                  (:ok m)
                    match (:key entry)
                      (:tag k)
                        match (:val entry)
                          (:string v)
                            Result :ok $ &map:assoc m (to-tag k) v
                          _ $ Result :err |expected-string-value
                      _ $ Result :err |expected-tag-key
          :examples $ []
          :schema $ quote $ Fn (List TwigEntry)
            -> $ Result (Map Tag String) String
        'try-twig-val->client-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->client-router (val)
            match val
              (:map entries)
                match (twig-req-tag entries |name)
                  (:err e) (Result :err e)
                  (:ok name)
                    match
                      twig-map-find entries $ TwigKey :tag |data
                      (:none)
                        Result :ok $ ClientRouter :name name :data $ RouterData :empty
                      (:some data-val)
                        match (try-twig-val->router-data name data-val)
                          (:err e) (Result :err e)
                          (:ok rd)
                            Result :ok $ ClientRouter :name name :data rd
              _ $ Result :err |expected-client-router-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result ClientRouter String
        'try-twig-val->client-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->client-user (val)
            match val
              (:map entries)
                match (twig-req-str entries |name)
                  (:err e) (Result :err e)
                  (:ok name)
                    match (twig-req-str entries |id)
                      (:err e) (Result :err e)
                      (:ok id)
                        match (twig-req-str entries |nickname)
                          (:err e) (Result :err e)
                          (:ok nickname)
                            match (twig-opt-string entries |avatar)
                              (:err e) (Result :err e)
                              (:ok avatar)
                                Result :ok $ ClientUser :name name :id id :nickname nickname :avatar avatar
              _ $ Result :err |expected-client-user-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result ClientUser String
        'try-twig-val->date-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->date-info (val)
            match val
              (:map entries)
                match (twig-req-num entries |year)
                  (:err e) (Result :err e)
                  (:ok year)
                    match (twig-req-num entries |month)
                      (:err e) (Result :err e)
                      (:ok month)
                        match (twig-req-num entries |day)
                          (:err e) (Result :err e)
                          (:ok day)
                            Result :ok $ app.util/DateInfo :year year :month month :day day
              _ $ Result :err |expected-date-info-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result app.util/DateInfo String
        'try-twig-val->diary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->diary (val)
            match val
              (:map entries)
                match (twig-req-str entries |food)
                  (:err e) (Result :err e)
                  (:ok food)
                    match (twig-req-str entries |sleep)
                      (:err e) (Result :err e)
                      (:ok sleep)
                        match (twig-req-str entries |mood)
                          (:err e) (Result :err e)
                          (:ok mood)
                            match (twig-req-str entries |place)
                              (:err e) (Result :err e)
                              (:ok place)
                                match (twig-req-str entries |highlight)
                                  (:err e) (Result :err e)
                                  (:ok highlight)
                                    match (twig-req-str entries |met)
                                      (:err e) (Result :err e)
                                      (:ok met)
                                        match (twig-req-str entries |exercise)
                                          (:err e) (Result :err e)
                                          (:ok exercise)
                                            match (twig-req-str entries |pains)
                                              (:err e) (Result :err e)
                                              (:ok pains)
                                                match (twig-req-str entries |text)
                                                  (:err e) (Result :err e)
                                                  (:ok text)
                                                    match (twig-opt-string entries |date)
                                                      (:err e) (Result :err e)
                                                      (:ok date)
                                                        match (twig-opt-number entries |time)
                                                          (:err e) (Result :err e)
                                                          (:ok time)
                                                            Result :ok $ Diary :food food :sleep sleep :mood mood :place place :highlight highlight :met met :exercise exercise :pains pains :text text :date date :time time
              _ $ Result :err |expected-diary-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result Diary String
        'try-twig-val->message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->message (val)
            match val
              (:map entries)
                match (twig-req-str entries |id)
                  (:err e) (Result :err e)
                  (:ok id)
                    match (twig-req-str entries |text)
                      (:err e) (Result :err e)
                      (:ok text)
                        Result :ok $ Message :id id :text text
              _ $ Result :err |expected-message-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result Message String
        'try-twig-val->messages $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->messages (val)
            match val
              (:map entries)
                let
                    init $ Result :ok $ {}
                  foldl entries init $ fn (acc entry)
                    hint-fn $ Fn
                      Result (Map String Message) String
                      , TwigEntry $ ->
                        Result (Map String Message) String
                    match acc
                      (:err e) (Result :err e)
                      (:ok m)
                        match (:key entry)
                          (:string k)
                            match
                              try-twig-val->message $ :val entry
                              (:err e) (Result :err e)
                              (:ok msg)
                                Result :ok $ &map:assoc m k msg
                          _ $ Result :err |expected-string-message-key
              _ $ Result :err |expected-messages-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result (Map String Message) String
        'try-twig-val->personal-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->personal-field (val)
            match val
              (:nil)
                let
                    opt $ assert-type None $ Option PersonalScalar
                  Result :ok opt
              (:string s) (Result :ok s)
              (:number n)
                let
                    scalar $ assert-type n PersonalScalar
                    opt $ assert-type (Some scalar) (Option PersonalScalar)
                  Result :ok opt
              _ $ Result :err |expected-personal-field
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result PersonalField String
        'try-twig-val->router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->router (val)
            match val
              (:map entries)
                match (twig-req-tag entries |name)
                  (:err e) (Result :err e)
                  (:ok name)
                    match
                      twig-map-find entries $ TwigKey :tag |data
                      (:none)
                        Result :ok $ Router :name name :data None
                      (:some data-val)
                        match data-val
                          (:nil)
                            Result :ok $ Router :name name :data None
                          (:map data-entries)
                            match (try-twig-entries->tag-str-map data-entries)
                              (:err e) (Result :err e)
                              (:ok m)
                                Result :ok $ Router :name name :data $ Some m
                          _ $ Result :err |expected-router-data-map-or-nil
              _ $ Result :err |expected-router-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result Router String
        'try-twig-val->router-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->router-data (route-name val)
            match val
              (:nil)
                Result :ok $ RouterData :empty
              (:bool b)
                if b (Result :err |invalid-router-data-bool)
                  Result :ok $ RouterData :empty
              (:map entries)
                match route-name
                  :home $ let
                      init $ Result :ok $ {}
                      decoded $ foldl entries init $ fn (acc entry)
                        hint-fn $ Fn
                          Result
                            Map String $ Map Tag String
                            , String
                          , TwigEntry $ ->
                            Result
                              Map String $ Map Tag String
                              , String
                        match acc
                          (:err e) (Result :err e)
                          (:ok m)
                            match (:key entry)
                              (:string date)
                                match (:val entry)
                                  (:map inner)
                                    match (try-twig-entries->tag-str-map inner)
                                      (:err e) (Result :err e)
                                      (:ok im)
                                        Result :ok $ &map:assoc m date im
                                  _ $ Result :err |expected-overview-entry-map
                              _ $ Result :err |expected-overview-date-key
                    match decoded
                      (:err e) (Result :err e)
                      (:ok m)
                        Result :ok $ RouterData :overview m
                  :profile $ let
                      init $ Result :ok $ {}
                      decoded $ foldl entries init $ fn (acc entry)
                        hint-fn $ Fn
                          Result (Map Number String) String
                          , TwigEntry $ ->
                            Result (Map Number String) String
                        match acc
                          (:err e) (Result :err e)
                          (:ok m)
                            match (:key entry)
                              (:number sid)
                                match (:val entry)
                                  (:string nickname)
                                    Result :ok $ &map:assoc m sid nickname
                                  _ $ Result :err |expected-member-nickname-string
                              _ $ Result :err |expected-member-sid-number
                    match decoded
                      (:err e) (Result :err e)
                      (:ok m)
                        Result :ok $ RouterData :members m
                  :data $ let
                      init $ Result :ok $ {}
                      decoded $ foldl entries init $ fn (acc entry)
                        hint-fn $ Fn
                          Result
                            Map String $ Map Tag PersonalField
                            , String
                          , TwigEntry $ ->
                            Result
                              Map String $ Map Tag PersonalField
                              , String
                        match acc
                          (:err e) (Result :err e)
                          (:ok m)
                            match (:key entry)
                              (:string date)
                                match (:val entry)
                                  (:map inner)
                                    let
                                        inner-init $ Result :ok $ {}
                                        inner-decoded $ foldl inner inner-init $ fn (iacc ientry)
                                          hint-fn $ Fn
                                            Result (Map Tag PersonalField) String
                                            , TwigEntry $ ->
                                              Result (Map Tag PersonalField) String
                                          match iacc
                                            (:err e) (Result :err e)
                                            (:ok im)
                                              match (:key ientry)
                                                (:tag k)
                                                  match
                                                    try-twig-val->personal-field $ :val ientry
                                                    (:err e) (Result :err e)
                                                    (:ok pf)
                                                      Result :ok $ &map:assoc im (to-tag k) pf
                                                _ $ Result :err |expected-personal-field-tag-key
                                      match inner-decoded
                                        (:err e) (Result :err e)
                                        (:ok im)
                                          Result :ok $ &map:assoc m date im
                                  _ $ Result :err |expected-personal-entry-map
                              _ $ Result :err |expected-personal-date-key
                    match decoded
                      (:err e) (Result :err e)
                      (:ok m)
                        Result :ok $ RouterData :personal-data m
                  _ $ Result :ok $ RouterData :empty
              _ $ Result :err |expected-router-data-map-or-nil
          :examples $ []
          :schema $ quote $ Fn Tag TwigVal
            -> $ Result RouterData String
        'try-twig-val->session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-twig-val->session (val)
            match val
              (:map entries)
                match (twig-req-num entries |id)
                  (:err e) (Result :err e)
                  (:ok id)
                    match (twig-req-str entries |nickname)
                      (:err e) (Result :err e)
                      (:ok nickname)
                        match (twig-opt-string entries |user-id)
                          (:err e) (Result :err e)
                          (:ok user-id)
                            match
                              twig-map-find entries $ TwigKey :tag |router
                              (:none) (Result :err |missing-session-router)
                              (:some router-val)
                                match (try-twig-val->router router-val)
                                  (:err e) (Result :err e)
                                  (:ok r)
                                    match
                                      twig-map-find entries $ TwigKey :tag |messages
                                      (:none) (Result :err |missing-session-messages)
                                      (:some msgs-val)
                                        match (try-twig-val->messages msgs-val)
                                          (:err e) (Result :err e)
                                          (:ok msgs)
                                            match
                                              twig-map-find entries $ TwigKey :tag |cursor
                                              (:none) (Result :err |missing-session-cursor)
                                              (:some cursor-val)
                                                match (try-twig-val->date-info cursor-val)
                                                  (:err e) (Result :err e)
                                                  (:ok cursor)
                                                    Result :ok $ Session :id id :nickname nickname :router r :messages msgs :cursor cursor :user-id user-id
              _ $ Result :err |expected-session-map
          :examples $ []
          :schema $ quote $ Fn TwigVal
            -> $ Result Session String
        'twig-opt-number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-opt-number (entries name)
            match
              twig-map-find entries $ TwigKey :tag name
              (:none) (Result :ok None)
              (:some val)
                match val
                  (:nil) (Result :ok None)
                  (:number n)
                    Result :ok $ Some n
                  _ $ Result :err $ str "|expected optional number for :" name
          :examples $ []
          :schema $ quote $ Fn (List TwigEntry) String
            -> $ Result (Option Number) String
        'twig-opt-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-opt-string (entries name)
            match
              twig-map-find entries $ TwigKey :tag name
              (:none) (Result :ok None)
              (:some val)
                match val
                  (:nil) (Result :ok None)
                  (:string s)
                    Result :ok $ Some s
                  _ $ Result :err $ str "|expected optional string for :" name
          :examples $ []
          :schema $ quote $ Fn (List TwigEntry) String
            -> $ Result (Option String) String
        'twig-req-bool $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-req-bool (entries name)
            match
              twig-map-find entries $ TwigKey :tag name
              (:some val)
                match val
                  (:bool b) (Result :ok b)
                  _ $ Result :err $ str "|expected bool for :" name
              (:none)
                Result :err $ str "|missing field :" name
          :examples $ []
          :schema $ quote $ Fn (List TwigEntry) String
            -> $ Result Bool String
        'twig-req-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-req-num (entries name)
            match
              twig-map-find entries $ TwigKey :tag name
              (:some val)
                match val
                  (:number n) (Result :ok n)
                  _ $ Result :err $ str "|expected number for :" name
              (:none)
                Result :err $ str "|missing field :" name
          :examples $ []
          :schema $ quote $ Fn (List TwigEntry) String
            -> $ Result Number String
        'twig-req-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-req-str (entries name)
            match
              twig-map-find entries $ TwigKey :tag name
              (:some val)
                match val
                  (:string s) (Result :ok s)
                  _ $ Result :err $ str "|expected string for :" name
              (:none)
                Result :err $ str "|missing field :" name
          :examples $ []
          :schema $ quote $ Fn (List TwigEntry) String
            -> $ Result String String
        'twig-req-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-req-tag (entries name)
            match
              twig-map-find entries $ TwigKey :tag name
              (:some val)
                match val
                  (:tag t)
                    Result :ok $ to-tag t
                  _ $ Result :err $ str "|expected tag for :" name
              (:none)
                Result :err $ str "|missing field :" name
          :examples $ []
          :schema $ quote $ Fn (List TwigEntry) String
            -> $ Result Tag String
        'twig-tag-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-tag-entry (name val)
            TwigEntry :key (TwigKey :tag name) :val val
          :examples $ []
          :schema $ quote $ Fn String TwigVal (-> TwigEntry)
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            User :name | :id | :nickname | :avatar None :password | :diaries $ {}
          :examples $ []
          :schema $ quote User
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require
            app.util :refer $ get-native-today!
            recollect.edn-diff :refer $ TwigVal TwigEntry TwigKey twig-map-find twig-opt-str
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number TwigVal)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            if
              path-exists? $ dbg storage-file
              do (println "|Found local EDN data") (load-stored-db! storage-file)
              do (println "|Found no data") schema/database
          :examples $ []
          :schema $ quote $ Ref schema/Database
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref (cumulo-reel.core/ReelState schema/Database)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            cumulo-reel.core/ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref (cumulo-reel.core/ReelState schema/Database)
        'check-today! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn check-today! ()
            let
                today $ get-native-today!
                reel @*reel
                db $ :db reel
              when
                not= today $ :today db
                println "|A new day:" today
                dispatch! (schema/Op :today today) -1
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'decode-credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-credentials (raw)
            match (schema/try-decode-credentials raw)
              (:ok credentials) credentials
              (:err _) (raise |Invalid-credentials)
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ List String
            :generics Input
        'decode-legacy-op-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-legacy-op-edn (edn-val)
            match edn-val
              (:list items)
                if
                  = 0 $ .len items
                  raise |Unsupported-client-operation
                  let
                      head $ &list:nth items 0
                      argc $ .len items
                      op-name $ match head
                        (:tag s) s
                        (:symbol s) s
                        _ $ raise |Unsupported-client-operation
                    match op-name
                      |session/set-cursor $ if (= 2 argc)
                        schema/Op :session/set-cursor $ edn->date-info $ &list:nth items 1
                        raise |Unsupported-client-operation
                      |session/merge-cursor $ if (= 2 argc)
                        match (&list:nth items 1)
                          (:map m)
                            schema/Op :session/merge-cursor $ schema/CursorPatch :year (edn-opt-num m |year) :month (edn-opt-num m |month) :day $ edn-opt-num m |day
                          _ $ raise |Invalid-client-operation-payload
                        raise |Unsupported-client-operation
                      |session/remove-message $ if (= 2 argc)
                        match (&list:nth items 1)
                          (:map m)
                            schema/Op :session/remove-message $ schema/Message :id (edn-str m |id) :text $ edn-str m |text
                          _ $ raise |Invalid-client-operation-payload
                        raise |Unsupported-client-operation
                      |session/connect $ if (= 1 argc) (schema/Op :session/connect) (raise |Unsupported-client-operation)
                      |session/disconnect $ if (= 1 argc) (schema/Op :session/disconnect) (raise |Unsupported-client-operation)
                      |user/log-in $ cond
                          = 2 argc
                          schema/Op :user/log-in $ edn->credentials $ &list:nth items 1
                        (= 3 argc)
                          schema/Op :user/log-in $ edn->credentials $ EdnValue :list
                            [] (&list:nth items 1) (&list:nth items 2)
                        true $ raise |Unsupported-client-operation
                      |user/sign-up $ cond
                          = 2 argc
                          schema/Op :user/sign-up $ edn->credentials $ &list:nth items 1
                        (= 3 argc)
                          schema/Op :user/sign-up $ edn->credentials $ EdnValue :list
                            [] (&list:nth items 1) (&list:nth items 2)
                        true $ raise |Unsupported-client-operation
                      |user/log-out $ if (= 1 argc) (schema/Op :user/log-out) (raise |Unsupported-client-operation)
                      |router/change $ if (= 2 argc)
                        schema/Op :router/change $ edn->router $ &list:nth items 1
                        raise |Unsupported-client-operation
                      |diary/add-one $ if (= 2 argc)
                        schema/Op :diary/add-one $ edn->diary $ &list:nth items 1
                        raise |Unsupported-client-operation
                      |diary/change $ if (= 2 argc)
                        match (&list:nth items 1)
                          (:map m)
                            let
                                field $ match (edn-field m |field)
                                  (:some fv)
                                    match fv
                                      (:tag ft) (to-tag ft)
                                      _ $ raise |Invalid-client-operation-payload
                                  (:none) (raise |Invalid-client-operation-payload)
                              schema/Op :diary/change $ schema/DiaryChange :field field :date (edn-str m |date) :data $ edn-str m |data
                          _ $ raise |Invalid-client-operation-payload
                        raise |Unsupported-client-operation
                      |diary/copy-yesterday $ if (= 2 argc)
                        match (&list:nth items 1)
                          (:map m)
                            match (edn-field m |date-info)
                              (:some dv)
                                schema/Op :diary/copy-yesterday $ schema/CopyYesterday :date-info $ edn->date-info dv
                              (:none) (raise |Invalid-client-operation-payload)
                          _ $ raise |Invalid-client-operation-payload
                        raise |Unsupported-client-operation
                      |today $ if (= 2 argc)
                        schema/Op :today $ edn->date-info $ &list:nth items 1
                        raise |Unsupported-client-operation
                      |effect/persist $ if (= 1 argc) (schema/Op :effect/persist) (raise |Unsupported-client-operation)
                      |effect/ping $ if (= 1 argc) (schema/Op :effect/ping) (raise |Unsupported-client-operation)
                      |effect/pong $ if (= 1 argc) (schema/Op :effect/pong) (raise |Unsupported-client-operation)
                      |effect/connect $ if (= 1 argc) (schema/Op :effect/connect) (raise |Unsupported-client-operation)
                      |reel/reset $ if (= 1 argc) (schema/Op :reel/reset) (raise |Unsupported-client-operation)
                      |reel/merge $ if (= 1 argc) (schema/Op :reel/merge) (raise |Unsupported-client-operation)
                      _ $ raise |Unsupported-client-operation
              _ $ raise |Unsupported-client-operation
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> schema/Op)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $ generate-id!
                op-time $ -> (get-time!) get-timestamp
              if config/dev? $ println |Dispatch! (&enum:nth op 0) sid
              match op
                (:effect/persist) (persist-db!)
                (:effect/ping) (wss-send! sid "|[] :effect/pong")
                _ $ reset! *reel $ reel-reducer @*reel updater op sid op-id op-time config/dev?
              , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op Number (-> Unit) (:features :io :state)
        'edn->credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->credentials (val)
            match val
              (:list items)
                if
                  = 2 $ .len items
                  match (&list:nth items 0)
                    (:string u)
                      match (&list:nth items 1)
                        (:string p) ([] u p)
                        _ $ raise |Invalid-credentials
                    _ $ raise |Invalid-credentials
                  raise |Invalid-credentials
              _ $ raise |Invalid-credentials
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ List String
        'edn->date-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->date-info (val)
            match val
              (:map m)
                app.util/DateInfo :year (edn-num m |year) :month (edn-num m |month) :day $ edn-num m |day
              _ $ raise |Invalid-client-operation-payload
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> app.util/DateInfo)
        'edn->diary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->diary (val)
            match val
              (:map m)
                schema/Diary :food (edn-str-or m |food |) :sleep (edn-str-or m |sleep |) :mood (edn-str-or m |mood |) :place (edn-str-or m |place |) :highlight (edn-str-or m |highlight |) :met (edn-str-or m |met |) :exercise (edn-str-or m |exercise |) :pains (edn-str-or m |pains |) :text (edn-str-or m |text |) :date (edn-opt-str m |date) :time $ edn-opt-num m |time
              _ $ raise |Invalid-client-operation-payload
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> schema/Diary)
        'edn->router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->router (val)
            match val
              (:map m)
                let
                    name $ match (edn-field m |name)
                      (:some v)
                        match v
                          (:tag t) (to-tag t)
                          _ $ raise |Invalid-client-operation-payload
                      (:none) (raise |Invalid-client-operation-payload)
                    data $ match (edn-field m |data)
                      (:none) None
                      (:some dv)
                        match dv
                          (:nil) None
                          (:map dm)
                            Some $ &map:fold-kv dm ({})
                              fn (acc k v)
                                hint-fn $ Fn (Map Tag String) EdnValue EdnValue $ -> (Map Tag String)
                                match k
                                  (:tag tk)
                                    match v
                                      (:string s)
                                        &map:assoc acc (to-tag tk) s
                                      _ $ raise |Invalid-client-operation-payload
                                  _ $ raise |Invalid-client-operation-payload
                          _ $ raise |Invalid-client-operation-payload
                  schema/Router :name name :data data
              _ $ raise |Invalid-client-operation-payload
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> schema/Router)
        'edn-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-field (m key-name)
            &map:get m $ EdnValue :tag key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String
            -> $ Option EdnValue
        'edn-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-num (m key-name)
            match (edn-field m key-name)
              (:some v)
                match v
                  (:number n) n
                  _ $ raise |Invalid-client-operation-payload
              (:none) (raise |Invalid-client-operation-payload)
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String (-> Number)
        'edn-opt-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-opt-num (m key-name)
            match (edn-field m key-name)
              (:none) None
              (:some v)
                match v
                  (:nil) None
                  (:number n) (Some n)
                  _ $ raise |Invalid-client-operation-payload
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String
            -> $ Option Number
        'edn-opt-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-opt-str (m key-name)
            match (edn-field m key-name)
              (:none) None
              (:some v)
                match v
                  (:nil) None
                  (:string s) (Some s)
                  _ $ raise |Invalid-client-operation-payload
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String
            -> $ Option String
        'edn-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-str (m key-name)
            match (edn-field m key-name)
              (:some v)
                match v
                  (:string s) s
                  _ $ raise |Invalid-client-operation-payload
              (:none) (raise |Invalid-client-operation-payload)
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String (-> String)
        'edn-str-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-str-or (m key-name fallback)
            match (edn-field m key-name)
              (:none) fallback
              (:some v)
                match v
                  (:nil) fallback
                  (:string s) s
                  _ $ raise |Invalid-client-operation-payload
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String (-> String)
        'get-backup-path! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-backup-path! ()
            let
                today $ get-native-today!
              join-path $ [] calcit-dirname |backups
                str $ :month today
                str (:day today) |-snapshot.cirru
          :examples $ []
          :schema $ quote $ Fn (-> String)
        'load-stored-db! $ %{} 'CodeEntry
          :doc "|Load storage and rewrite legacy map data into the current typed schema before serving clients."
          :code $ quote $ defn load-stored-db! (path)
            let
                text $ read-file path
              match (try-parse-stored-db-with-format text)
                (:ok format)
                  match format
                    (:typed db) db
                    (:legacy db)
                      do (migrate-storage! path text db) db
                (:err reason)
                  raise $ str |Invalid-stored-database:- reason
          :examples $ []
          :schema $ quote $ Fn String (-> schema/Database) (:features :io)
          :tests $ []
            %{} 'TestEntry
              :name |invalid-input-preserves-storage-and-existing-backup
              :code $ quote $ let
                  root $ match (get-env |DIARY_STORAGE_TEST_DIR)
                    (:some value) value
                    (:none)
                      raise |Run-yarn-test-boundaries-for-filesystem-fixtures
                  path $ str root |/invalid-storage.cirru
                  backup $ str path |.legacy-backup.cirru
                  backup-text |existing-backup-fixture
                  invalid $ format-cirru-edn $ {} (:sessions |invalid)
                    :users $ {}
                    :today $ {} (:year 2026) (:month 9) (:day 30)
                each ([] |{ invalid)
                  fn (text) (write-file path text) (write-file backup backup-text)
                    assert= true $ try
                      do (load-stored-db! path) false
                      fn (message)
                        hint-fn $ Fn String $ -> Bool
                        , true
                    assert= text $ read-file path
                    assert= backup-text $ read-file backup
                    assert= false $ path-exists? $ str path |.migrating
              :tags $ #{} :filesystem :regression
            %{} 'TestEntry
              :name |valid-legacy-migration-preserves-existing-backup
              :code $ quote $ let
                  root $ match (get-env |DIARY_STORAGE_TEST_DIR)
                    (:some value) value
                    (:none)
                      raise |Run-yarn-test-boundaries-for-filesystem-fixtures
                  path $ str root |/valid-storage.cirru
                  backup $ str path |.legacy-backup.cirru
                  backup-text |existing-backup-fixture
                  legacy-text $ format-cirru-edn $ {}
                    :sessions $ {}
                    :users $ {}
                    :today $ {} (:year 2026) (:month 9) (:day 30)
                write-file path legacy-text
                write-file backup backup-text
                assert= 2026 $ :year $ :today (load-stored-db! path)
                assert= backup-text $ read-file backup
                assert= false $ path-exists? $ str path |.migrating
                match
                  try-parse-stored-db-with-format $ read-file path
                  (:ok format)
                    match format
                      (:typed _) &unit
                      _ $ raise |Migrated-file-is-not-typed
                  (:err _) (raise |Migrated-file-is-invalid)
              :tags $ #{} :filesystem :regression
            %{} 'TestEntry
              :name |valid-legacy-migration-creates-byte-identical-backup
              :code $ quote $ let
                  root $ match (get-env |DIARY_STORAGE_TEST_DIR)
                    (:some value) value
                    (:none)
                      raise |Run-yarn-test-boundaries-for-filesystem-fixtures
                  path $ str root |/first-migration-storage.cirru
                  backup $ str path |.legacy-backup.cirru
                  legacy-text $ format-cirru-edn $ {}
                    :sessions $ {}
                    :users $ {}
                    :today $ {} (:year 2026) (:month 9) (:day 30)
                assert= false $ path-exists? backup
                write-file path legacy-text
                let
                    db $ load-stored-db! path
                    typed-text $ read-file path
                  assert= legacy-text $ read-file backup
                  assert= false $ path-exists? $ str path |.migrating
                  match (try-parse-stored-db-with-format typed-text)
                    (:ok format)
                      match format
                        (:typed parsed) (assert= db parsed)
                        _ $ raise |Migrated-file-is-not-typed
                    (:err _) (raise |Migrated-file-is-invalid)
                  assert= db $ load-stored-db! path
                  assert= typed-text $ read-file path
                  assert= legacy-text $ read-file backup
              :tags $ #{} :filesystem :regression
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                port $ config/resolve-port $ get-env |port
              run-server! port
              println $ str "|Server started on port:" port
            ; "|init it before doing multi-threading"
            identity @*reader-reel
            set-interval 200 $ fn () $ render-loop!
            set-interval 600000 $ fn () $ persist-db!
            on-control-c on-exit!
            set-interval 37000 $ fn () $ check-today!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'migrate-storage! $ %{} 'CodeEntry
          :doc "|Back up legacy text, validate a typed temporary file, then atomically replace storage."
          :code $ quote $ defn migrate-storage! (path legacy-text db)
            let
                backup-file $ str path |.legacy-backup.cirru
                migration-file $ str path |.migrating
                typed-content $ format-stored-db db
              when
                not $ path-exists? backup-file
                check-write-file! backup-file legacy-text
              check-write-file! migration-file typed-content
              validate-storage-migration migration-file
              rename! migration-file path
              println $ str "|Migrated storage to typed data; legacy backup: " backup-file
              , &unit
          :examples $ []
          :schema $ quote $ Fn String String schema/Database (-> Unit) (:features :io)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! () (persist-db!) (; println "|exit code is...") (quit! 0)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'parse-client-op $ %{} 'CodeEntry
          :doc "|Accept nominal operations and legacy map payloads from JS clients."
          :code $ quote $ defn parse-client-op (text)
            match (try-parse-cirru-edn-as text app.schema/Op)
              (:ok op)
                match op
                  (:user/log-in credentials)
                    schema/Op :user/log-in $ decode-credentials credentials
                  (:user/sign-up credentials)
                    schema/Op :user/sign-up $ decode-credentials credentials
                  _ op
              (:err _)
                match (edn:parse text)
                  (:ok edn-val) (decode-legacy-op-edn edn-val)
                  (:err _)
                    match
                      edn:parse $ strip-legacy-op-headers text
                      (:ok edn-val) (decode-legacy-op-edn edn-val)
                      (:err _) (raise |Unsupported-client-operation)
          :examples $ []
          :schema $ quote $ Fn String (-> schema/Op)
          :tests $ []
            %{} 'TestEntry (:name |decodes-legacy-map-date-payload)
              :code $ quote $ let
                  legacy "|:: 'session/set-cursor $ {} (:year 2026) (:month 9) (:day 29)"
                  op $ parse-client-op legacy
                match op
                  (:session/set-cursor date)
                    assert= 2026 $ :year date
                  _ $ raise |Expected-cursor-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |decodes-legacy-struct-date-payload)
              :code $ quote $ let
                  legacy "|:: 'session/set-cursor $ %{} 'DateInfo (:year 2026) (:month 9) (:day 30)"
                  op $ parse-client-op legacy
                match op
                  (:session/set-cursor date)
                    assert= 30 $ :day date
                  _ $ raise |Expected-cursor-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |decodes-nested-legacy-map-payload)
              :code $ quote $ let
                  legacy "|:: 'diary/copy-yesterday $ {} (:date-info ({} (:year 2026) (:month 9) (:day 29)))"
                  op $ parse-client-op legacy
                match op
                  (:diary/copy-yesterday payload)
                    let
                        typed $ assert-type payload schema/CopyYesterday
                        date $ assert-type (:date-info typed) 'app.util/DateInfo
                      assert= 29 $ :day date
                  _ $ raise |Expected-copy-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |decodes-nested-legacy-struct-payload)
              :code $ quote $ let
                  legacy "|:: 'diary/copy-yesterday $ %{} 'CopyYesterday (:date-info (%{} 'DateInfo (:year 2026) (:month 9) (:day 30)))"
                  op $ parse-client-op legacy
                match op
                  (:diary/copy-yesterday payload)
                    let
                        typed $ assert-type payload schema/CopyYesterday
                        date $ assert-type (:date-info typed) 'app.util/DateInfo
                      assert= 30 $ :day date
                  _ $ raise |Expected-copy-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |decodes-legacy-login-payloads)
              :code $ quote $ do
                let
                    op $ parse-client-op "|:: 'user/log-in $ [] |name |password"
                  match op
                    (:user/log-in credentials)
                      assert= ([] |name |password) credentials
                    _ $ raise |Expected-login-operation
                let
                    op $ parse-client-op "|:: 'user/sign-up |name |password"
                  match op
                    (:user/sign-up credentials)
                      assert= ([] |name |password) credentials
                    _ $ raise |Expected-signup-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |decodes-legacy-ping)
              :code $ quote $ let
                  op $ parse-client-op "|:: 'effect/ping"
                match op
                  (:effect/ping) (assert= true true)
                  _ $ raise |Expected-ping-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |fills-omitted-router-data)
              :code $ quote $ let
                  legacy "|:: 'router/change $ {} (:name :diary)"
                  op $ parse-client-op legacy
                match op
                  (:router/change payload)
                    let
                        router $ assert-type payload schema/Router
                      do
                        assert= :diary $ :name router
                        assert= None $ :data router
                  _ $ raise |Expected-router-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |fills-omitted-cursor-patch-fields)
              :code $ quote $ let
                  legacy "|:: 'session/merge-cursor $ {} (:month 9)"
                  op $ parse-client-op legacy
                match op
                  (:session/merge-cursor payload)
                    let
                        patch $ assert-type payload schema/CursorPatch
                      do
                        assert= (Some 9) (:month patch)
                        assert= None $ :year patch
                  _ $ raise |Expected-cursor-patch-operation
              :tags $ #{} :regression
            %{} 'TestEntry (:name |preserves-nominal-operation-payload)
              :code $ quote $ let
                  original $ schema/Op :session/set-cursor $ app.util/DateInfo :year 2026 :month 9 :day 29
                  op $ parse-client-op $ format-cirru-edn original
                assert= original op
              :tags $ #{} :regression
            %{} 'TestEntry
              :name |preserves-optional-diary-fields-in-typed-payload
              :code $ quote $ each
                []
                  struct-with schema/diary
                    :date $ Some |2026-09-29
                    :text |entry
                    :time $ Some 123
                  struct-with schema/diary
                    :date $ Some |2026-09-29
                    :text |entry
                fn (diary)
                  hint-fn $ Fn schema/Diary $ -> Unit
                  let
                      original $ schema/Op :diary/add-one diary
                    assert= original $ parse-client-op $ format-cirru-edn original
              :tags $ #{} :regression
            %{} 'TestEntry (:name |saves-diary-from-client-map-payload)
              :code $ quote $ let
                  user $ struct-with schema/user (:id |user-1) (:name |tester)
                  session $ schema/Session :id 1 :nickname | :router schema/router :messages ({}) :user-id (Some |user-1) :cursor $ app.util/DateInfo :year 2026 :month 9 :day 29
                  db $ schema/Database :users
                    {} $ |user-1 user
                    , :sessions
                      {} $ 1 session
                      , :today $ app.util/DateInfo :year 2026 :month 9 :day 29
                  op $ parse-client-op "|:: 'diary/add-one $ {} (:date |2026-09-29) (:text |saved-entry)"
                  updated $ match op
                    (:diary/add-one payload) (diary-updater/add-one db payload 1 |op-1 123)
                    _ $ raise |Expected-diary-add-operation
                  updated-user $ .unwrap $ &map:get (:users updated) |user-1
                  saved $ .unwrap $ &map:get (:diaries updated-user) |2026-09-29
                do
                  assert= |saved-entry $ :text saved
                  assert= (Some 123) (:time saved)
              :tags $ #{} :regression
            %{} 'TestEntry (:name |updates-cursor-from-partial-map-payload)
              :code $ quote $ let
                  cursor $ app.util/DateInfo :year 2026 :month 8 :day 29
                  op $ parse-client-op "|:: 'session/merge-cursor $ {} (:month 9)"
                  updated-cursor $ match op
                    (:session/merge-cursor payload) (session-updater/merge-cursor-value cursor payload)
                    _ $ raise |Expected-cursor-patch-operation
                assert= 9 $ :month updated-cursor
              :tags $ #{} :regression
            %{} 'TestEntry
              :name |rejects-malformed-login-and-signup-before-update
              :code $ quote $ each
                [] "|:: 'user/log-in $ [] |fixture-user" "|:: 'user/sign-up $ [] |fixture-user |fixture-password |extra" "|:: 'user/log-in $ [] |fixture-user 42" "|:: 'user/sign-up 42 |fixture-password"
                  format-cirru-edn $ schema/Op :user/log-in $ [] |fixture-user
                  format-cirru-edn $ schema/Op :user/sign-up $ [] |fixture-user |fixture-password |extra
                fn (raw)
                  hint-fn $ Fn String $ -> Unit
                  assert= |Invalid-credentials $ try
                    do (parse-client-op raw) |unexpected-success
                    fn (message)
                      hint-fn $ Fn String $ -> String
                      , message
              :tags $ #{} :regression
            %{} 'TestEntry (:name |rejects-invalid-protocol-before-update)
              :code $ quote $ each
                [] "|:: 'unknown-operation" "|:: 'user/log-in" "|:: 'user/log-in |fixture-user |fixture-password |extra" "|:: 'user/sign-up $ [] |fixture-user ([] |fixture-password)" "|:: 'session/set-cursor $ {} (:year 2026) (:month |invalid) (:day 4)"
                fn (raw)
                  hint-fn $ Fn String $ -> Unit
                  assert= true $ try
                    do (parse-client-op raw) false
                    fn (message)
                      hint-fn $ Fn String $ -> Bool
                      , true
              :tags $ #{} :regression
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                db $ :db @*reel
                file-content $ format-stored-db db
                storage-path storage-file
                backup-path $ get-backup-path!
              check-write-file! storage-path file-content
              check-write-file! backup-path file-content
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated..")
            if (not config/dev?) (raise "|reloading only happens in dev mode")
            reset! *reel $ refresh-reel @*reel @*initial-db updater-from-record
            sync-clients! @*reader-reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! ()
            when
              not $ identical? @*reader-reel @*reel
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            wss-serve! (&{} :port port)
              fn (data)
                match data
                  (:connect sid)
                    do (swap! *client-caches &map:dissoc sid)
                      dispatch! (schema/Op :session/connect) sid
                      println "|New client."
                  (:message sid msg)
                    let
                        action $ parse-client-op msg
                      dispatch! action sid
                  (:disconnect sid)
                    do (println "|Client closed!") (swap! *client-caches &map:dissoc sid)
                      dispatch! (schema/Op :session/disconnect) sid
                  _ $ eprintln "|unknown data:" data
                , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number (-> Unit) (:features :io :state)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            if (empty? calcit-dirname)
              str calcit-dirname $ :storage-file config/site
              str calcit-dirname |/ $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'strip-legacy-op-headers $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn strip-legacy-op-headers (text)
            let
                trimmed $ .trim text
                with-list $ if (.starts-with? trimmed "|:: ")
                  str "|[] " $ .slice trimmed 3
                  , trimmed
              -> with-list (&str:replace "|%{} 'DateInfo " "|{} ") (&str:replace "|%{} 'CursorPatch " "|{} ") (&str:replace "|%{} 'Message " "|{} ") (&str:replace "|%{} 'Router " "|{} ") (&str:replace "|%{} 'Diary " "|{} ") (&str:replace "|%{} 'DiaryChange " "|{} ") (&str:replace "|%{} 'CopyYesterday " "|{} ")
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            let
                db $ :db reel
                reel-length $ .len $ :records reel
              wss-each! $ fn (sid)
                let
                    session $ assert-type
                      match
                        get (:sessions db) sid
                        (:some found) found
                        (:none) schema/session
                      , schema/Session
                    new-store $ twig-container db session reel-length
                    next-twig $ schema/client-store->twig-val new-store
                  match
                    diff-client-twig (get @*client-caches sid) next-twig
                    (:some frame)
                      do (wss-send! sid frame) (swap! *client-caches assoc sid next-twig)
                    (:none) &unit
                , &unit
          :examples $ []
          :schema $ quote $ Fn (cumulo-reel.core/ReelState schema/Database) (-> Unit) (:features :state)
          :tests $ [] $ %{} 'TestEntry (:name |empty-client-sync-returns-unit)
            :code $ quote $ let
                before @*client-caches
              assert= &unit $ sync-clients! @*reel
              assert= before @*client-caches
            :tags $ #{} :native-wss-contract
        'updater-from-record $ %{} 'CodeEntry
          :doc "|Decode one recorded reel entry before replaying it through the typed updater."
          :code $ quote $ defn updater-from-record (db op sid op-id op-time)
            updater db (decode-map-as op 'app.schema/Op) (decode-map-as sid 'Number) (decode-map-as op-id 'String) (decode-map-as op-time 'Number)
          :examples $ []
          :schema $ quote $ Fn schema/Database OpInput SidInput IdInput TimeInput (-> schema/Database) (:generics OpInput SidInput IdInput TimeInput) (:features :io)
        'validate-storage-migration $ %{} 'CodeEntry
          :doc "|Check the typed temporary file without changing storage, backups or the candidate."
          :code $ quote $ defn validate-storage-migration (path)
            match
              try-parse-cirru-edn-as (read-file path) app.schema/Database
              (:ok _) &unit
              (:err reason)
                raise $ str "|Typed storage migration validation failed: " reason
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :io)
          :tests $ [] $ %{} 'TestEntry
            :name |invalid-candidate-is-retained-with-original-and-backup
            :code $ quote $ let
                root $ match (get-env |DIARY_STORAGE_TEST_DIR)
                  (:some value) value
                  (:none)
                    raise |Run-yarn-test-boundaries-for-filesystem-fixtures
                path $ str root |/candidate-storage.cirru
                backup $ str path |.legacy-backup.cirru
                candidate $ str path |.migrating
                original |original-storage-fixture
                saved-backup |existing-backup-fixture
                invalid |invalid-candidate-fixture
              write-file path original
              write-file backup saved-backup
              write-file candidate invalid
              assert= true $ try
                do (validate-storage-migration candidate) false
                fn (message)
                  hint-fn $ Fn String $ -> Bool
                  , true
              assert= original $ read-file path
              assert= saved-backup $ read-file backup
              assert= invalid $ read-file candidate
            :tags $ #{} :filesystem :regression
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.updater :refer $ updater
            app.updater.diary :as diary-updater
            app.updater.session :as session-updater
            cumulo-reel.core :refer $ reel-reducer refresh-reel
            app.config :as config
            app.twig.container :refer $ twig-container
            recollect.edn-diff :refer $ TwigVal diff-client-twig
            wss.core :refer $ wss-serve! wss-send! wss-each!
            app.util :refer $ get-native-today!
            app.$meta :refer $ calcit-dirname
            calcit.std.fs :refer $ path-exists? check-write-file! rename!
            calcit.std.time :refer $ set-interval
            calcit.std.date :refer $ get-time! extract-time get-timestamp
            calcit.std.path :refer $ join-path
            app.storage :refer $ format-stored-db parse-stored-db-with-format try-parse-stored-db-with-format
    'app.storage $ %{} 'FileEntry
      :defs $ {}
        'StoredDbFormat $ %{} 'CodeEntry
          :doc "|Identifies whether storage was already typed or decoded through the legacy compatibility path."
          :code $ quote $ defenum StoredDbFormat (:typed app.schema/Database) (:legacy app.schema/Database)
          :examples $ []
          :schema $ quote EnumDef
        'edn-map-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-map-field (m key-name)
            &map:get m $ EdnValue :tag key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String
            -> $ Option EdnValue
        'edn-opt-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-opt-num (m key-name path)
            match (edn-map-field m key-name)
              (:none) None
              (:some v)
                match v
                  (:nil) None
                  (:number n) (Some n)
                  _ $ raise $ str path "|: expected optional number for :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String
            -> $ Option Number
        'edn-opt-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-opt-str (m key-name path)
            match (edn-map-field m key-name)
              (:none) None
              (:some v)
                match v
                  (:nil) None
                  (:string s) (Some s)
                  _ $ raise $ str path "|: expected optional string for :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String
            -> $ Option String
        'edn-opt-str-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-opt-str-or (m key-name default-val path)
            match (edn-map-field m key-name)
              (:none) default-val
              (:some v)
                match v
                  (:nil) default-val
                  (:string s) s
                  _ $ raise $ str path "|: expected string for :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String String (-> String)
        'edn-req-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-req-num (m key-name path)
            match (edn-map-field m key-name)
              (:some v)
                match v
                  (:number n) n
                  _ $ raise $ str path "|: expected number for :" key-name
              (:none)
                raise $ str path "|: missing :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String (-> Number)
        'edn-req-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-req-str (m key-name path)
            match (edn-map-field m key-name)
              (:some v)
                match v
                  (:string s) s
                  _ $ raise $ str path "|: expected string for :" key-name
              (:none)
                raise $ str path "|: missing :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String (-> String)
        'format-stored-db $ %{} 'CodeEntry
          :doc "|Serialize the typed database without transient sessions."
          :code $ quote $ defn format-stored-db (db)
            format-cirru-edn $ struct-with db $ :sessions ({})
          :examples $ []
          :schema $ quote $ Fn schema/Database (-> String)
        'normalize-stored-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-stored-db (raw)
            match raw
              (:map db)
                let
                    today $ match (edn-map-field db |today)
                      (:some tv)
                        match tv
                          (:map tm)
                            app.util/DateInfo :year (edn-req-num tm |year |$.today) :month (edn-req-num tm |month |$.today) :day $ edn-req-num tm |day |$.today
                          _ $ raise "|$.today: expected map"
                      (:none) (raise "|$.today: missing")
                    sessions-ok $ match (edn-map-field db |sessions)
                      (:some sv)
                        match sv
                          (:map sm)
                            &map:fold-kv sm &unit $ fn (acc k val)
                              hint-fn $ Fn Unit EdnValue EdnValue $ -> Unit
                              match k
                                (:number _) acc
                                _ $ raise "|$.sessions: expected number keys"
                          _ $ raise "|$.sessions: expected map"
                      (:none) (raise "|$.sessions: missing")
                    users $ match (edn-map-field db |users)
                      (:some uv)
                        match uv
                          (:map um)
                            &map:fold-kv um ({})
                              fn (acc k raw-user)
                                hint-fn $ Fn (Map String schema/User) EdnValue EdnValue $ -> (Map String schema/User)
                                match k
                                  (:string uid)
                                    match raw-user
                                      (:nil) acc
                                      (:map umap)
                                        let
                                            diaries $ match (edn-map-field umap |diaries)
                                              (:none) ({})
                                              (:some dv)
                                                match dv
                                                  (:nil) ({})
                                                  (:map dm)
                                                    &map:fold-kv dm ({})
                                                      fn (dacc dk raw-diary)
                                                        hint-fn $ Fn (Map String schema/Diary) EdnValue EdnValue $ -> (Map String schema/Diary)
                                                        match dk
                                                          (:string date)
                                                            match raw-diary
                                                              (:nil) dacc
                                                              _ $ &map:assoc dacc date $ normalize-stored-diary raw-diary
                                                          _ $ raise "|$.users.*.diaries: expected string key"
                                                  _ $ raise "|$.users.*.diaries: expected map or nil"
                                            user $ schema/User :name (edn-req-str umap |name |$.users.*) :id (edn-req-str umap |id |$.users.*) :nickname (edn-req-str umap |nickname |$.users.*) :password (edn-req-str umap |password |$.users.*) :avatar (edn-opt-str umap |avatar |$.users.*) :diaries diaries
                                          &map:assoc acc uid user
                                      _ $ raise "|$.users.*: expected map or nil"
                                  _ $ raise "|$.users: expected string key"
                          _ $ raise "|$.users: expected map"
                      (:none) (raise "|$.users: missing")
                  schema/Database :sessions ({}) :users users :today today
              _ $ raise "|$: expected map"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> schema/Database)
          :tests $ [] $ %{} 'TestEntry (:name |normalizes-empty-legacy-records)
            :code $ quote $ let
                raw-text "|{} (:sessions $ {}) (:today $ {} (:year 2026) (:month 9) (:day 29)) (:users $ {} (|empty-user nil) (|user-1 $ {} (:name |user-1) (:id |user-1) (:nickname |User) (:password |secret) (:avatar nil) (:diaries $ {} (|2026-09-28 nil) (|2026-09-29 $ {} (:text |legacy-entry) (:date |2026-09-29) (:time 123)) (|2026-09-30 $ {} (:text |no-time) (:date nil) (:time nil)))) (|user-2 $ {} (:name |user-2) (:id |user-2) (:nickname |User) (:password |secret) (:avatar nil) (:diaries nil)))"
                db $ parse-stored-db raw-text
                user $ .unwrap $ &map:get (:users db) |user-1
                diaries $ :diaries user
                diary $ .unwrap $ &map:get diaries |2026-09-29
              do
                assert= 2 $ .len $ :users db
                assert= 2 $ .len diaries
                assert= false $ contains? diaries |2026-09-28
                assert= |legacy-entry $ :text diary
                assert= | $ :sleep diary
                assert= None $ :avatar user
                assert= (Some |2026-09-29) (:date diary)
                assert= (Some 123) (:time diary)
                let
                    no-time $ .unwrap $ &map:get diaries |2026-09-30
                  assert= None $ :date no-time
                  assert= None $ :time no-time
                match
                  parse-stored-db-with-format $ format-stored-db db
                  (:typed typed-db) (assert= db typed-db)
                  _ $ raise |Expected-typed-storage
                assert= 0 $ .len $ :diaries
                  .unwrap $ &map:get (:users db) |user-2
            :tags $ #{} :regression
        'normalize-stored-diary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-stored-diary (raw)
            match raw
              (:map m)
                schema/Diary :food (edn-opt-str-or m |food | |$.users.*.diaries.*) :sleep (edn-opt-str-or m |sleep | |$.users.*.diaries.*) :mood (edn-opt-str-or m |mood | |$.users.*.diaries.*) :place (edn-opt-str-or m |place | |$.users.*.diaries.*) :highlight (edn-opt-str-or m |highlight | |$.users.*.diaries.*) :met (edn-opt-str-or m |met | |$.users.*.diaries.*) :exercise (edn-opt-str-or m |exercise | |$.users.*.diaries.*) :pains (edn-opt-str-or m |pains | |$.users.*.diaries.*) :text (edn-opt-str-or m |text | |$.users.*.diaries.*) :date (edn-opt-str m |date |$.users.*.diaries.*) :time $ edn-opt-num m |time |$.users.*.diaries.*
              _ $ raise "|$.users.*.diaries.*: expected map"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> schema/Diary)
        'parse-stored-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-stored-db (text)
            match (parse-stored-db-with-format text)
              (:typed db) db
              (:legacy db) db
          :examples $ []
          :schema $ quote $ Fn String (-> schema/Database)
        'parse-stored-db-with-format $ %{} 'CodeEntry
          :doc "|Decode typed storage directly and mark data that required legacy normalization."
          :code $ quote $ defn parse-stored-db-with-format (text)
            match (try-parse-stored-db-with-format text)
              (:ok res) res
              (:err reason) (raise reason)
          :examples $ []
          :schema $ quote $ Fn String (-> StoredDbFormat)
          :tests $ []
            %{} 'TestEntry (:name |legacy-data-serializes-as-typed-storage)
              :code $ quote $ let
                  legacy-text $ format-cirru-edn $ {}
                    :sessions $ {}
                    :users $ {}
                    :today $ {} (:year 2026) (:month 9) (:day 30)
                match (parse-stored-db-with-format legacy-text)
                  (:legacy db)
                    match
                      parse-stored-db-with-format $ format-stored-db db
                      (:typed typed-db)
                        do
                          assert= 2026 $ :year $ :today typed-db
                          assert= 0 $ .len $ :sessions typed-db
                      _ $ raise |Expected-typed-storage
                  _ $ raise |Expected-legacy-storage
              :tags $ #{} :regression
            %{} 'TestEntry
              :name |migrates-typed-storage-written-with-nil-optionals
              :code $ quote $ let
                  text "|%{} 'Database (:sessions ({})) (:today (%{} 'DateInfo (:day 29) (:month 9) (:year 2026))) (:users ({} (|u1 (%{} 'User (:avatar nil) (:id |u1) (:name |u1) (:nickname |) (:password |) (:diaries ({} (|2026-09-29 (%{} 'Diary (:date |2026-09-29) (:exercise |) (:food |) (:highlight |) (:met |) (:mood |) (:pains |) (:place |) (:sleep |) (:text |hi) (:time 123)))))))))"
                match (parse-stored-db-with-format text)
                  (:legacy db)
                    let
                        user $ .unwrap $ &map:get (:users db) |u1
                        diary $ .unwrap $ &map:get (:diaries user) |2026-09-29
                      assert= None $ :avatar user
                      assert= (Some |2026-09-29) (:date diary)
                      assert= (Some 123) (:time diary)
                      assert= |hi $ :text diary
                  _ $ raise |Expected-legacy-storage
              :tags $ #{} :regression
            %{} 'TestEntry (:name |rejects-invalid-legacy-session-container)
              :code $ quote $ let
                  text $ format-cirru-edn $ {} (:sessions |invalid-sessions)
                    :users $ {}
                    :today $ {} (:year 2026) (:month 9) (:day 30)
                assert= true $ try
                  do (parse-stored-db-with-format text) false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    , true
              :tags $ #{} :regression
        'strip-legacy-struct-headers $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn strip-legacy-struct-headers (text)
            -> text (&str:replace "|%{} 'Database " "|{} ") (&str:replace "|%{} 'DateInfo " "|{} ") (&str:replace "|%{} 'User " "|{} ") (&str:replace "|%{} 'Diary " "|{} ")
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'try-edn-opt-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-edn-opt-num (m key-name path)
            match (edn-map-field m key-name)
              (:none) (Result :ok None)
              (:some v)
                match v
                  (:nil) (Result :ok None)
                  (:number n)
                    Result :ok $ Some n
                  _ $ Result :err $ str path "|: expected optional number for :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String
            -> $ Result (Option Number) String
        'try-edn-opt-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-edn-opt-str (m key-name path)
            match (edn-map-field m key-name)
              (:none) (Result :ok None)
              (:some v)
                match v
                  (:nil) (Result :ok None)
                  (:string s)
                    Result :ok $ Some s
                  _ $ Result :err $ str path "|: expected optional string for :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String
            -> $ Result (Option String) String
        'try-edn-opt-str-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-edn-opt-str-or (m key-name default-val path)
            match (edn-map-field m key-name)
              (:none) (Result :ok default-val)
              (:some v)
                match v
                  (:nil) (Result :ok default-val)
                  (:string s) (Result :ok s)
                  _ $ Result :err $ str path "|: expected string for :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String String
            -> $ Result String String
        'try-edn-req-num $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-edn-req-num (m key-name path)
            match (edn-map-field m key-name)
              (:some v)
                match v
                  (:number n) (Result :ok n)
                  _ $ Result :err $ str path "|: expected number for :" key-name
              (:none)
                Result :err $ str path "|: missing :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String
            -> $ Result Number String
        'try-edn-req-str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-edn-req-str (m key-name path)
            match (edn-map-field m key-name)
              (:some v)
                match v
                  (:string s) (Result :ok s)
                  _ $ Result :err $ str path "|: expected string for :" key-name
              (:none)
                Result :err $ str path "|: missing :" key-name
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String String
            -> $ Result String String
        'try-normalize-stored-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-normalize-stored-db (raw)
            match raw
              (:map db)
                let?
                    today $ match (edn-map-field db |today)
                      (:some tv)
                        match tv
                          (:map tm)
                            let?
                                year $ try-edn-req-num tm |year |$.today
                                month $ try-edn-req-num tm |month |$.today
                                day $ try-edn-req-num tm |day |$.today
                              Result :ok $ app.util/DateInfo :year year :month month :day day
                          _ $ Result :err "|$.today: expected map"
                      (:none) (Result :err "|$.today: missing")
                    sessions-ok $ match (edn-map-field db |sessions)
                      (:some sv)
                        match sv
                          (:map sm)
                            &map:fold-kv sm (Result :ok &unit)
                              fn (acc k _val)
                                hint-fn $ Fn (Result Unit String) EdnValue EdnValue $ -> (Result Unit String)
                                match acc
                                  (:err e) (Result :err e)
                                  (:ok _)
                                    match k
                                      (:number _) (Result :ok &unit)
                                      _ $ Result :err "|$.sessions: expected number keys"
                          _ $ Result :err "|$.sessions: expected map"
                      (:none) (Result :err "|$.sessions: missing")
                    users $ match (edn-map-field db |users)
                      (:some uv)
                        match uv
                          (:map um)
                            &map:fold-kv um
                              Result :ok $ {}
                              fn (acc k raw-user)
                                hint-fn $ Fn
                                  Result (Map String schema/User) String
                                  , EdnValue EdnValue $ ->
                                    Result (Map String schema/User) String
                                match acc
                                  (:err e) (Result :err e)
                                  (:ok m-acc)
                                    match k
                                      (:string uid)
                                        match raw-user
                                          (:nil) (Result :ok m-acc)
                                          (:map umap)
                                            let?
                                                diaries $ match (edn-map-field umap |diaries)
                                                  (:none)
                                                    Result :ok $ {}
                                                  (:some dv)
                                                    match dv
                                                      (:nil)
                                                        Result :ok $ {}
                                                      (:map dm)
                                                        &map:fold-kv dm
                                                          Result :ok $ {}
                                                          fn (dacc dk raw-diary)
                                                            hint-fn $ Fn
                                                              Result (Map String schema/Diary) String
                                                              , EdnValue EdnValue $ ->
                                                                Result (Map String schema/Diary) String
                                                            match dacc
                                                              (:err e) (Result :err e)
                                                              (:ok dm-acc)
                                                                match dk
                                                                  (:string date)
                                                                    match raw-diary
                                                                      (:nil) (Result :ok dm-acc)
                                                                      _ $ let?
                                                                          diary $ try-normalize-stored-diary raw-diary
                                                                        Result :ok $ &map:assoc dm-acc date diary
                                                                  _ $ Result :err "|$.users.*.diaries: expected string key"
                                                      _ $ Result :err "|$.users.*.diaries: expected map or nil"
                                                name $ try-edn-req-str umap |name |$.users.*
                                                id $ try-edn-req-str umap |id |$.users.*
                                                nickname $ try-edn-req-str umap |nickname |$.users.*
                                                password $ try-edn-req-str umap |password |$.users.*
                                                avatar $ try-edn-opt-str umap |avatar |$.users.*
                                              Result :ok $ &map:assoc m-acc uid $ schema/User :name name :id id :nickname nickname :password password :avatar avatar :diaries diaries
                                          _ $ Result :err "|$.users.*: expected map or nil"
                                      _ $ Result :err "|$.users: expected string key"
                          _ $ Result :err "|$.users: expected map"
                      (:none) (Result :err "|$.users: missing")
                  Result :ok $ schema/Database :sessions ({}) :users users :today today
              _ $ Result :err "|$: expected map"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result schema/Database String
        'try-normalize-stored-diary $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-normalize-stored-diary (raw)
            match raw
              (:map m)
                let?
                    food $ try-edn-opt-str-or m |food | |$.users.*.diaries.*
                    sleep $ try-edn-opt-str-or m |sleep | |$.users.*.diaries.*
                    mood $ try-edn-opt-str-or m |mood | |$.users.*.diaries.*
                    place $ try-edn-opt-str-or m |place | |$.users.*.diaries.*
                    highlight $ try-edn-opt-str-or m |highlight | |$.users.*.diaries.*
                    met $ try-edn-opt-str-or m |met | |$.users.*.diaries.*
                    exercise $ try-edn-opt-str-or m |exercise | |$.users.*.diaries.*
                    pains $ try-edn-opt-str-or m |pains | |$.users.*.diaries.*
                    text $ try-edn-opt-str-or m |text | |$.users.*.diaries.*
                    date $ try-edn-opt-str m |date |$.users.*.diaries.*
                    time $ try-edn-opt-num m |time |$.users.*.diaries.*
                  Result :ok $ schema/Diary :food food :sleep sleep :mood mood :place place :highlight highlight :met met :exercise exercise :pains pains :text text :date date :time time
              _ $ Result :err "|$.users.*.diaries.*: expected map"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result schema/Diary String
        'try-parse-stored-db-with-format $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-parse-stored-db-with-format (text)
            match (try-parse-cirru-edn-as text app.schema/Database)
              (:ok data)
                Result :ok $ StoredDbFormat :typed data
              (:err _)
                match (edn:parse text)
                  (:ok edn-val)
                    let?
                        db $ try-normalize-stored-db edn-val
                      Result :ok $ StoredDbFormat :legacy db
                  (:err _)
                    match
                      edn:parse $ strip-legacy-struct-headers text
                      (:ok edn-val)
                        let?
                            db $ try-normalize-stored-db edn-val
                          Result :ok $ StoredDbFormat :legacy db
                      (:err reason) (Result :err reason)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result StoredDbFormat String
          :tests $ []
            %{} 'TestEntry (:name |preserves-typed-and-legacy-result-variants)
              :code $ quote $ let
                  legacy-text $ format-cirru-edn $ {}
                    :sessions $ {}
                    :users $ {}
                    :today $ {} (:year 2026) (:month 9) (:day 30)
                match (try-parse-stored-db-with-format legacy-text)
                  (:ok format)
                    match format
                      (:legacy db)
                        match
                          try-parse-stored-db-with-format $ format-stored-db db
                          (:ok typed-format)
                            match typed-format
                              (:typed typed-db)
                                assert= 2026 $ :year $ :today typed-db
                              _ $ raise |Expected-typed-storage-result
                          (:err _) (raise |Valid-typed-storage-rejected)
                      _ $ raise |Expected-legacy-storage-result
                  (:err _) (raise |Valid-legacy-storage-rejected)
              :tags $ #{} :regression
            %{} 'TestEntry
              :name |rejects-malformed-text-and-open-container-shapes
              :code $ quote $ let
                  today $ {} (:year 2026) (:month 9) (:day 30)
                  texts $ [] |{ (format-cirru-edn 42)
                    format-cirru-edn $ []
                    format-cirru-edn $ {}
                      :users $ {}
                      :today today
                    format-cirru-edn $ {} (:sessions |invalid)
                      :users $ {}
                      :today today
                    format-cirru-edn $ {}
                      :sessions $ []
                      :users $ {}
                      :today today
                    format-cirru-edn $ {}
                      :sessions $ {}
                      :users 42
                      :today today
                    format-cirru-edn $ {}
                      :sessions $ {}
                      :users $ {} $ |bad-user 42
                      :today today
                    format-cirru-edn $ {}
                      :sessions $ {}
                      :users $ {}
                      :today $ {} (:year 2026) (:month |invalid) (:day 30)
                each texts $ fn (text)
                  match (try-parse-stored-db-with-format text)
                    (:err reason)
                      assert |reports-a-decoder-error $ not $ empty? reason
                    (:ok _) (raise |Malformed-storage-was-accepted)
              :tags $ #{} :regression
            %{} 'TestEntry (:name |reports-container-and-deep-diary-paths)
              :code $ quote $ let
                  today $ {} (:year 2026) (:month 9) (:day 30)
                  cases $ []
                    [] |sessions $ format-cirru-edn $ {} (:sessions |invalid)
                      :users $ {}
                      :today today
                    [] |users $ format-cirru-edn $ {}
                      :sessions $ {}
                      :users 42
                      :today today
                    [] |food "|{} (:sessions $ {}) (:today $ {} (:year 2026) (:month 9) (:day 30)) (:users $ {} $ |fixture-user $ {} (:name |fixture-user) (:id |fixture-user) (:nickname |Fixture) (:password |fixture-password) (:avatar nil) (:diaries $ {} $ |2026-09-30 $ {} (:food 42) (:text |fixture-text)))"
                each cases $ fn (entry)
                  let
                      field $ -> (entry .get 0) (.unwrap)
                      text $ -> (entry .get 1) (.unwrap)
                    match (try-parse-stored-db-with-format text)
                      (:err reason)
                        assert |reports-the-failed-field $ reason .includes? field
                      (:ok _) (raise |Invalid-storage-field-was-accepted)
              :tags $ #{} :regression
      :ns $ %{} 'NsEntry
        :doc "|Pure checked storage decoding. Filesystem migration remains in app.server."
        :code $ quote $ ns app.storage
          :require $ app.schema :as schema
    'app.style $ %{} 'FileEntry
      :defs $ {} $ 'link
        %{} 'CodeEntry (:doc |)
          :code $ quote $ def link
            {} (:text-decoration :underline) (:cursor :pointer)
              :color $ hsl 240 80 80
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/CssValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
    'app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'personal-fields $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn personal-fields (diary)
            {}
              :mood $ :mood diary
              :highlight $ :highlight diary
              :food $ :food diary
              :sleep $ :sleep diary
              :met $ :met diary
              :exercise $ :exercise diary
              :place $ :place diary
              :date $ :date diary
              :time $ :time diary
          :examples $ []
          :schema $ quote $ Fn schema/Diary
            -> $ Map Tag schema/PersonalField
          :tests $ [] $ %{} 'TestEntry (:name |preserves-wire-fields-and-options)
            :code $ quote $ let
                entry $ struct-with schema/diary (:mood |calm) (:food |rice) (:text |private-body) (:pains |private-pains)
                  :date $ Some |2026-09-29
                  :time $ Some 123
                projected $ personal-fields entry
                blank $ personal-fields schema/diary
              assert= |calm $ .unwrap $ get projected :mood
              assert= |rice $ .unwrap $ get projected :food
              assert= (Some |2026-09-29)
                .unwrap $ get projected :date
              assert= (Some 123)
                .unwrap $ get projected :time
              assert= None $ .unwrap $ get blank :date
              assert= None $ .unwrap $ get blank :time
              assert= false $ .contains-key? projected :text
              assert= false $ .contains-key? projected :pains
            :tags $ #{} :regression
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session reel-length)
            let
                router $ :router session
                session-count $ .len $ :sessions db
                color $ rand-hex-color!
                logged-out $ schema/ClientStore :logged-in? false :session session :reel-length reel-length :router
                  schema/ClientRouter :name (:name router) :data $ schema/RouterData :empty
                  , :today (:today db) :count session-count :color color :user None :diary None
              match (:user-id session)
                (:some user-id-value)
                  let
                      user-id $ assert-type user-id-value String
                    match
                      get (:users db) user-id
                      (:some user)
                        let
                            client-router $ match (:name router)
                              :home $ schema/ClientRouter :name (:name router) :data $ schema/RouterData :overview
                                twig-overview (:diaries user) (:cursor session)
                              :diary $ schema/ClientRouter :name (:name router) :data $ schema/RouterData :empty
                              :profile $ schema/ClientRouter :name (:name router) :data $ schema/RouterData :members
                                twig-members (:sessions db) (:users db)
                              :data $ schema/ClientRouter :name (:name router) :data $ schema/RouterData :personal-data
                                twig-personal-data $ :diaries user
                              _ $ schema/ClientRouter :name (:name router) :data $ schema/RouterData :empty
                            current-diary $ get (:diaries user)
                              format-to-date $ :cursor session
                          schema/ClientStore :logged-in? true :session session :reel-length reel-length :router client-router :today (:today db) :count session-count :color color :user
                            Some $ twig-user user
                            , :diary current-diary
                      (:none) logged-out
                (:none) logged-out
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Session Number (-> schema/ClientStore)
          :tests $ []
            %{} 'TestEntry (:name |optional-fields-round-trip-over-wire)
              :code $ quote $ let
                  today $ app.util/DateInfo :year 2026 :month 9 :day 29
                  entry $ struct-with schema/diary
                    :date $ Some |2026-09-29
                    :text |entry
                    :time $ Some 123
                  user $ struct-with schema/user (:id |user-1) (:name |tester) (:nickname |Tester)
                    :avatar $ Some |avatar.png
                    :diaries $ {} $ |2026-09-29 entry
                  guest $ struct-with schema/session (:id 1) (:cursor today)
                  member $ struct-with guest $ :user-id (Some |user-1)
                  db $ schema/Database :users
                    {} $ |user-1 user
                    , :sessions
                      {} $ 1 member
                      , :today today
                  send $ fn (session)
                    hint-fn $ Fn schema/Session $ -> schema/ClientStore
                    let
                        server-store $ twig-container db session 7
                        frame $ .unwrap $ recollect.edn-diff/diff-client-twig None (schema/client-store->twig-val server-store)
                        wire $ .unwrap $ edn:parse frame
                      match
                        app.client-state/try-client-message (recollect.edn-diff/TwigVal :nil) wire true
                        (:ok received)
                          match received
                            (:some snapshot) (:store snapshot)
                            (:none) (raise |Expected-store-snapshot)
                        (:err stage)
                          raise $ str |Wire-store-rejected: stage
                  member-store $ send member
                  guest-store $ send guest
                do
                  assert= (Some |user-1)
                    :user-id $ :session member-store
                  assert= (Some |avatar.png)
                    :avatar $ .unwrap $ :user member-store
                  assert= (Some entry) (:diary member-store)
                  assert= 7 $ :reel-length member-store
                  assert= None $ :user-id $ :session guest-store
                  assert= None $ :user guest-store
                  assert= None $ :diary guest-store
              :tags $ #{} :regression
            %{} 'TestEntry (:name |incremental-option-patches-apply-on-client)
              :code $ quote $ let
                  today $ app.util/DateInfo :year 2026 :month 9 :day 29
                  entry $ struct-with schema/diary
                    :date $ Some |2026-09-29
                    :text |entry
                    :time $ Some 123
                  edited $ struct-with entry (:text |edited) (:mood |calm)
                  guest $ struct-with schema/session (:id 1) (:cursor today)
                  member $ struct-with guest $ :user-id (Some |user-1)
                  store-of $ fn (diaries)
                    hint-fn $ Fn (Map String schema/Diary) (-> schema/ClientStore)
                    let
                        user $ struct-with schema/user (:id |user-1) (:name |tester) (:nickname |Tester) (:diaries diaries)
                        db $ schema/Database :users
                          {} $ |user-1 user
                          , :sessions
                            {} $ 1 member
                            , :today today
                      twig-container db member 0
                  step $ fn (base old-twig new-store)
                    hint-fn $ Fn recollect.edn-diff/TwigVal (Option recollect.edn-diff/TwigVal) schema/ClientStore $ -> schema/ClientSnapshot
                    let
                        next-twig $ schema/client-store->twig-val new-store
                        frame $ .unwrap $ recollect.edn-diff/diff-client-twig old-twig next-twig
                        wire $ .unwrap $ edn:parse frame
                        awaiting? $ match old-twig
                          (:none) true
                          (:some _) false
                      match (app.client-state/try-client-message base wire awaiting?)
                        (:ok received)
                          match received
                            (:some snapshot) snapshot
                            (:none) (raise |Expected-store-snapshot)
                        (:err stage)
                          raise $ str |Wire-store-rejected: stage
                  s0 $ store-of $ {}
                  s1 $ store-of $ {} (|2026-09-29 entry)
                  s2 $ store-of $ {} (|2026-09-29 edited)
                  c0 $ step (recollect.edn-diff/TwigVal :nil) None s0
                  c1 $ step (:raw c0)
                    Some $ :raw c0
                    , s1
                  c2 $ step (:raw c1)
                    Some $ :raw c1
                    , s2
                  c3 $ step (:raw c2)
                    Some $ :raw c2
                    , s0
                do
                  assert= None $ :diary $ :store c0
                  assert= (Some entry)
                    :diary $ :store c1
                  assert= (Some edited)
                    :diary $ :store c2
                  assert= None $ :diary $ :store c3
              :tags $ #{} :regression
        'twig-member-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-member-entry (users sid session)
            match (:user-id session)
              (:some user-id)
                match (get users user-id)
                  (:some user)
                    MapEntryDecision :keep sid $ :name user
                  (:none) (MapEntryDecision :drop)
              (:none) (MapEntryDecision :drop)
          :examples $ []
          :schema $ quote $ Fn (Map String schema/User) Number schema/Session
            -> $ MapEntryDecision Number String
        'twig-members $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-members (sessions users)
            filter-map-kv sessions $ fn (sid session)
              hint-fn $ Fn Number schema/Session $ -> (MapEntryDecision Number String)
              twig-member-entry users sid session
          :examples $ []
          :schema $ quote $ Fn (Map Number schema/Session) (Map String schema/User)
            -> $ Map Number String
          :tests $ [] $ %{} 'TestEntry (:name |keeps-number-keys-and-drops-unresolved-users)
            :code $ quote $ let
                make-session $ fn (id user-id)
                  hint-fn $ Fn Number (Option String) (-> schema/Session)
                  schema/Session :id id :user-id user-id :nickname | :messages ({}) :router (schema/Router :name :home :data None) :cursor $ app.util/DateInfo :year 2026 :month 9 :day 30
                users $ assert-type
                  {} $ |u $ schema/User :name |Ada :id |u :nickname |Ada :password | :avatar None :diaries ({})
                  Map String schema/User
                sessions $ assert-type
                  {}
                    7 $ make-session 7 $ Some |u
                    8 $ make-session 8 None
                    9 $ make-session 9 $ Some |missing
                  Map Number schema/Session
              assert=
                {} $ 7 |Ada
                twig-members sessions users
              assert= ({})
                twig-members
                  assert-type ({}) (Map Number schema/Session)
                  , users
              assert= ({})
                twig-members sessions $ assert-type ({}) (Map String schema/User)
            :tags $ #{} :regression
        'twig-overview $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-overview (diaries cursor)
            let
                month-prefix $ slice (format-to-date cursor) 0 $ Some 8
              filter-map-kv diaries $ fn (date diary)
                hint-fn $ Fn String schema/Diary $ ->
                  MapEntryDecision String $ Map Tag String
                if (starts-with? date month-prefix) (twig-overview-entry date diary) (MapEntryDecision :drop)
          :examples $ []
          :schema $ quote $ Fn (Map String schema/Diary) app.util/DateInfo
            -> $ Map String $ Map Tag String
          :tests $ [] $ %{} 'TestEntry (:name |only-builds-selected-month)
            :code $ quote $ let
                diaries $ {} (|2026-09-01 schema/diary) (|2026-09-30 schema/diary) (|2026-10-01 schema/diary) (|2025-09-01 schema/diary)
                cursor $ %{} app.util/DateInfo (:year 2026) (:month 9) (:day 15)
                overview $ twig-overview diaries cursor
              do
                assert= 2 $ .len overview
                assert= true $ contains? overview |2026-09-01
                assert= false $ contains? overview |2026-10-01
                assert= false $ contains? overview |2025-09-01
            :tags $ #{} :regression
        'twig-overview-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-overview-entry (date diary)
            MapEntryDecision :keep date $ {}
              :mood $ :mood diary
              :highlight $ :highlight diary
          :examples $ []
          :schema $ quote $ Fn String schema/Diary
            -> $ MapEntryDecision String $ Map Tag String
        'twig-personal-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-personal-data (diaries) (filter-map-kv diaries twig-personal-entry)
          :examples $ []
          :schema $ quote $ Fn (Map String schema/Diary)
            -> $ Map String $ Map Tag schema/PersonalField
        'twig-personal-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-personal-entry (date diary)
            MapEntryDecision :keep date $ personal-fields diary
          :examples $ []
          :schema $ quote $ Fn String schema/Diary
            -> $ MapEntryDecision String $ Map Tag schema/PersonalField
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require
            app.twig.user :refer $ twig-user
            calcit.std.rand :refer $ rand-hex-color!
            app.schema :as schema
            app.util :refer $ format-to-date
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user)
            schema/ClientUser :name (:name user) :id (:id user) :nickname (:nickname user) :avatar $ :avatar user
          :examples $ []
          :schema $ quote $ Fn schema/User (-> schema/ClientUser)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user
          :require $ app.schema :as schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid op-id op-time)
              (:session/disconnect) (session/disconnect db sid op-id op-time)
              (:session/remove-message message) (session/remove-message db message sid op-id op-time)
              (:session/set-cursor cursor) (session/set-cursor db cursor sid op-id op-time)
              (:session/merge-cursor patch) (session/merge-cursor db patch sid op-id op-time)
              (:user/log-in credentials)
                match (get credentials 0)
                  (:some username)
                    match (get credentials 1)
                      (:some password) (user/log-in db username password sid op-id op-time)
                      (:none) db
                  (:none) db
              (:user/sign-up credentials)
                match (get credentials 0)
                  (:some username)
                    match (get credentials 1)
                      (:some password) (user/sign-up db username password sid op-id op-time)
                      (:none) db
                  (:none) db
              (:user/log-out) (user/log-out db sid op-id op-time)
              (:router/change router-data) (router/change db router-data sid op-id op-time)
              (:diary/add-one diary-data) (diary/add-one db diary-data sid op-id op-time)
              (:diary/change change-data) (diary/change db change-data sid op-id op-time)
              (:diary/copy-yesterday payload) (diary/copy-yesterday db payload.:date-info sid op-id op-time)
              (:today date-info) (diary/set-today db date-info sid op-id op-time)
              _ $ do (eprintln "|Unknown op:" op) db
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Op Number String Number (-> schema/Database) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.diary :as diary) (app.schema :as schema)
            respo-message.updater :refer $ update-messages
    'app.updater.diary $ %{} 'FileEntry
      :defs $ {}
        'add-one $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-one (db diary-data sid op-id op-time)
            let
                session $ get (:sessions db) sid
              match session
                (:some session-data)
                  match (:user-id session-data)
                    (:some uid-value)
                      let
                          uid $ assert-type uid-value String
                        match
                          get (:users db) uid
                          (:some user)
                            match (:date diary-data)
                              (:some date)
                                let
                                    next-diary $ struct-with diary-data $ :time (Some op-time)
                                    next-user $ struct-with user $ :diaries
                                      assoc (:diaries user) date next-diary
                                  struct-with db $ :users $ assoc (:users db) uid next-user
                              (:none) db
                          (:none) db
                    (:none) db
                (:none) db
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Diary Number String Number (-> schema/Database)
        'change $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db change-data sid op-id op-time)
            let
                session $ get (:sessions db) sid
              match session
                (:some session-data)
                  match (:user-id session-data)
                    (:some uid-value)
                      let
                          uid $ assert-type uid-value String
                        match
                          get (:users db) uid
                          (:some user)
                            let
                                date $ :date change-data
                                old-diary $ match
                                  get (:diaries user) date
                                  (:some found) found
                                  (:none) schema/diary
                                changed-diary $ if
                                  = :food $ :field change-data
                                  struct-with old-diary $ :food $ :data change-data
                                  if
                                    = :sleep $ :field change-data
                                    struct-with old-diary $ :sleep $ :data change-data
                                    if
                                      = :mood $ :field change-data
                                      struct-with old-diary $ :mood $ :data change-data
                                      if
                                        = :place $ :field change-data
                                        struct-with old-diary $ :place $ :data change-data
                                        if
                                          = :highlight $ :field change-data
                                          struct-with old-diary $ :highlight $ :data change-data
                                          if
                                            = :met $ :field change-data
                                            struct-with old-diary $ :met $ :data change-data
                                            if
                                              = :exercise $ :field change-data
                                              struct-with old-diary $ :exercise $ :data change-data
                                              if
                                                = :pains $ :field change-data
                                                struct-with old-diary $ :pains $ :data change-data
                                                if
                                                  = :text $ :field change-data
                                                  struct-with old-diary $ :text $ :data change-data
                                                  , old-diary
                                next-diary $ struct-with changed-diary
                                  :date $ Some date
                                  :time $ Some op-time
                                next-user $ struct-with user $ :diaries
                                  assoc (:diaries user) date next-diary
                              struct-with db $ :users $ assoc (:users db) uid next-user
                          (:none) db
                    (:none) db
                (:none) db
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/DiaryChange Number String Number (-> schema/Database)
        'copy-yesterday $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn copy-yesterday (db date-info sid op-id op-time)
            let
                session $ get (:sessions db) sid
                today $ format-to-date date-info
                yesterday-info $ let
                    year $ :year date-info
                    month $ :month date-info
                    day $ :day date-info
                  if (> day 1)
                    struct-with date-info $ :day $ dec day
                    if (> month 1)
                      let
                          prev-month $ dec month
                          days $ app.util/get-days-by year prev-month
                        struct-with date-info (:month prev-month) (:day days)
                      app.util/DateInfo :year (dec year) :month 12 :day 31
                yesterday $ format-to-date yesterday-info
              match session
                (:some session-data)
                  match (:user-id session-data)
                    (:some uid-value)
                      let
                          uid $ assert-type uid-value String
                        match
                          get (:users db) uid
                          (:some user)
                            match
                              get (:diaries user) yesterday
                              (:some yesterday-diary)
                                let
                                    next-diary $ struct-with yesterday-diary
                                      :date $ Some today
                                      :time $ Some op-time
                                    next-user $ struct-with user $ :diaries
                                      assoc (:diaries user) today next-diary
                                  struct-with db $ :users $ assoc (:users db) uid next-user
                              (:none) db
                          (:none) db
                    (:none) db
                (:none) db
          :examples $ []
          :schema $ quote $ Fn schema/Database app.util/DateInfo Number String Number (-> schema/Database)
        'set-today $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-today (db op-data sid op-id op-time) (assoc db :today op-data)
          :examples $ []
          :schema $ quote $ Fn schema/Database app.util/DateInfo Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.diary
          :require (app.schema :as schema)
            app.util :refer $ format-to-date
            calcit.std.date :refer $ get-timestamp
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db router-data sid op-id op-time)
            let
                session $ assert-type
                  match
                    get (:sessions db) sid
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ struct-with session $ :router router-data
              struct-with db $ :sessions $ assoc (:sessions db) sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Router Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
          :require $ app.schema :as schema
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid op-id op-time)
            struct-with db $ :sessions $ assoc (:sessions db) sid
              struct-with schema/session $ :id sid
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid op-id op-time)
            struct-with db $ :sessions $ dissoc (:sessions db) sid
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'merge-cursor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn merge-cursor (db patch sid op-id op-time)
            let
                session $ assert-type
                  match
                    get (:sessions db) sid
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                cursor $ :cursor session
                next-cursor $ merge-cursor-value cursor patch
                next-session $ struct-with session $ :cursor next-cursor
              struct-with db $ :sessions $ assoc (:sessions db) sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/CursorPatch Number String Number (-> schema/Database)
        'merge-cursor-value $ %{} 'CodeEntry (:doc "|Apply an optional cursor patch to a date.")
          :code $ quote $ defn merge-cursor-value (cursor patch)
            match (:year patch)
              (:some value)
                struct-with cursor $ :year value
              (:none)
                match (:month patch)
                  (:some value)
                    struct-with cursor $ :month value
                  (:none)
                    match (:day patch)
                      (:some value)
                        struct-with cursor $ :day value
                      (:none) cursor
          :examples $ []
          :schema $ quote $ Fn app.util/DateInfo schema/CursorPatch (-> app.util/DateInfo)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db message sid op-id op-time)
            let
                session $ assert-type
                  match
                    get (:sessions db) sid
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ struct-with session $ :messages
                  dissoc (:messages session) (:id message)
              struct-with db $ :sessions $ assoc (:sessions db) sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Message Number String Number (-> schema/Database)
        'set-cursor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-cursor (db cursor sid op-id op-time)
            let
                session $ assert-type
                  match
                    get (:sessions db) sid
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ struct-with session $ :cursor cursor
              struct-with db $ :sessions $ assoc (:sessions db) sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database app.util/DateInfo Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'find-user-by-name $ %{} 'CodeEntry
          :doc "|Find a typed user by account name without erasing struct field types."
          :code $ quote $ defn find-user-by-name (users username)
            let
                matching-users $ filter-map-kv users $ fn (id user)
                  let
                      typed-user $ assert-type user schema/User
                    if
                      = username $ :name typed-user
                      MapEntryDecision :keep id typed-user
                      MapEntryDecision :drop
              first $ &set:to-list $ distinct-values matching-users
          :examples $ []
          :schema $ quote $ Fn (Map String schema/User) String
            -> $ Option schema/User
          :tests $ [] $ %{} 'TestEntry (:name |finds-typed-user-by-name)
            :code $ quote $ let
                user $ %{} schema/User (:name |chen) (:id |user-1) (:nickname |chen) (:password |unused-hash)
                  :diaries $ {}
                  :avatar None
                users $ {} $ |user-1 user
              do
                match (find-user-by-name users |chen)
                  (:some found)
                    assert= |user-1 $ :id found
                  (:none) (raise |expected-existing-user)
                match (find-user-by-name users |missing)
                  (:none) &unit
                  (:some _) (raise |unexpected-user)
            :tags $ #{} :regression
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db username password sid op-id op-time)
            let
                maybe-user $ find-user-by-name (:users db) username
                session $ assert-type
                  match
                    get (:sessions db) sid
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ match maybe-user
                  (:some user)
                    if
                      = (md5 password) (:password user)
                      struct-with session $ :user-id $ Some (:id user)
                      struct-with session $ :messages $ assoc (:messages session) op-id
                        schema/Message :id op-id :text $ str "|Wrong password for " username
                  (:none)
                    struct-with session $ :messages $ assoc (:messages session) op-id
                      schema/Message :id op-id :text $ str "|No user named: " username
              struct-with db $ :sessions $ assoc (:sessions db) sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database String String Number String Number (-> schema/Database)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db sid op-id op-time)
            let
                session $ assert-type
                  match
                    get (:sessions db) sid
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
                next-session $ struct-with session $ :user-id None
              struct-with db $ :sessions $ assoc (:sessions db) sid next-session
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db username password sid op-id op-time)
            let
                maybe-user $ find-user-by-name (:users db) username
                session $ assert-type
                  match
                    get (:sessions db) sid
                    (:some found) found
                    (:none) schema/session
                  , schema/Session
              if (.some? maybe-user)
                let
                    next-session $ struct-with session $ :messages
                      assoc (:messages session) op-id $ schema/Message :id op-id :text $ str "|Name is taken: " username
                  struct-with db $ :sessions $ assoc (:sessions db) sid next-session
                let
                    next-session $ struct-with session $ :user-id (Some op-id)
                    next-user $ struct-with schema/user (:id op-id) (:name username) (:nickname username)
                      :password $ md5 password
                      :avatar None
                  struct-with db
                    :sessions $ assoc (:sessions db) sid next-session
                    :users $ assoc (:users db) op-id next-user
          :examples $ []
          :schema $ quote $ Fn schema/Database String String Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require
            cumulo-util.core :refer $ find-first
            calcit.std.hash :refer $ md5
            app.schema :as schema
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'BrowserDate $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait BrowserDate
            .get-full-year $ Fn app.util/BrowserDate $ -> Number
            .get-month $ Fn app.util/BrowserDate $ -> Number
            .get-date $ Fn app.util/BrowserDate $ -> Number
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:get-date |getDate) (:get-full-year |getFullYear) (:get-month |getMonth)
          :schema $ quote Trait
          :tags $ #{} :ffi :js-host
        'DateInfo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DateInfo (:year Number) (:month Number) (:day Number)
          :examples $ []
          :schema $ quote StructDef
        'format-to-date $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-to-date (date-info)
            str (:year date-info) |-
              pad-start
                str $ :month date-info
                , 2 |0
              , |- $ pad-start
                str $ :day date-info
                , 2 |0
          :examples $ []
          :schema $ quote $ Fn DateInfo (-> String)
        'get-days-by $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-days-by (year month1)
            cond
                contains? months-has-30 month1
                , 30
              (contains? months-has-31 month1) 31
              true $ if
                zero? $ &number:rem year 100
                if
                  zero? $ &number:rem (/ year 100) 4
                  , 29 28
                if
                  zero? $ &number:rem year 4
                  , 29 28
          :examples $ []
          :schema $ quote $ Fn Number Number (-> Number)
        'get-native-today! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-native-today! ()
            let
                now $ extract-time $ get-time!
              DateInfo :year
                .unwrap $ get now :year
                , :month
                  .unwrap $ get now :month
                  , :day $ .unwrap $ get now :day
          :examples $ []
          :schema $ quote $ Fn (-> DateInfo)
        'get-today! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-today! ()
            let
                now $ js-cast (calcit.js/new js/Date) 'app.util/BrowserDate
              DateInfo :year (now .get-full-year) :month
                inc $ now .get-month
                , :day $ now .get-date
          :examples $ []
          :schema $ quote $ Fn (-> DateInfo) (:features :js-ffi)
          :tags $ #{} :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |checked-date-preserves-calendar-fields)
            :code $ quote $ assert= (DateInfo :year 2024 :month 1 :day 1) (get-today!)
            :tags $ #{} :browser-date-contract
        'get-yesterday! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-yesterday! ()
            let
                today $ get-today!
                year $ :year today
                month $ :month today
                day $ :day today
              if (> day 1)
                DateInfo :year year :month month :day $ dec day
                if (> month 1)
                  let
                      previous-month $ dec month
                    DateInfo :year year :month previous-month :day $ get-days-by year previous-month
                  DateInfo :year (dec year) :month 12 :day 31
          :examples $ []
          :schema $ quote $ Fn (-> DateInfo) (:features :js-ffi)
          :tags $ #{} :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |checked-date-preserves-year-rollover)
            :code $ quote $ assert= (DateInfo :year 2023 :month 12 :day 31) (get-yesterday!)
            :tags $ #{} :browser-date-contract
        'months-has-30 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def months-has-30 (#{} 4 6 9 11)
          :examples $ []
          :schema $ quote $ Set Number
        'months-has-31 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def months-has-31 (#{} 1 3 5 7 8 10 12)
          :examples $ []
          :schema $ quote $ Set Number
        'pad-start $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn pad-start (acc n c)
            if
              &>= (.len acc) n
              , acc $ recur (str c acc) (dec n) c
          :examples $ []
          :schema $ quote $ Fn String Number String (-> String)
        'zero? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn zero? (x) (= 0 x)
          :examples $ []
          :schema $ quote $ Fn Number (-> Bool)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
          :require
            calcit.std.date :refer $ get-time! extract-time
            |luxon :refer $ DateTime
