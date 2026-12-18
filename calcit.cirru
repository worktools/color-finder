
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                states $ :states store
              div
                {} $ :style ui/global
                respo.core/keyed-> ({})
                  map-indexed color-categories $ fn (idx category)
                    respo.core/keyed-element idx $ div
                      {} $ :style $ .merge ui/row
                        {} (:margin |32px) (:border-bottom "|1px solid #eee")
                      div
                        {} $ :style $ {} (:width |200px)
                        <> (:category category)
                          {} (:font-family ui/font-fancy) (:font-size |20px)
                            :color $ hsl 0 0 60
                      respo.comp.space/space-y 16
                      respo.core/keyed->
                        {} $ :style ui/column
                        map-indexed (:colors category)
                          fn (idx2 color)
                            respo.core/keyed-component idx2 $ comp-pigment
                              decode-map-as
                                >> states $ str idx |+ idx2
                                Map respo.schema/CoordKey app.schema/StateValue
                              , color
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control
                  , None
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :js-ffi :state
        'comp-pigment $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-pigment (states color)
            div
              {} $ :style $ .merge ui/row
                {} (:margin-bottom |16px) (:align-items |center)
              comp-copied states (:value color)
                div $ {} $ :style
                  {} (:width |64px) (:height |32px)
                    :background-color $ :value color
                    :border "|1px solid #eee"
              respo.comp.space/space-x 16
              <> (:comment color)
                {}
                  :color $ hsl 0 0 70
                  :white-space |nowrap
                  :text-overflow |ellipsis
                  :overflow |hidden
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue) app.schema/Color (-> respo.schema/Component) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp list-> >> <> div button textarea span
            reel.comp.reel :refer $ comp-typed-reel
            app.config :refer $ dev?
            app.schema :refer $ color-categories
            app.comp.copied :refer $ comp-copied
    'app.comp.copied $ %{} 'FileEntry
      :defs $ {}
        'comp-copied $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-copied (states value child)
            let
                cursor $ read-copy-cursor states
                visible? $ read-copy-visible? states
              div
                {}
                  :style $ {} (:position |relative) (:cursor |pointer)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                      :features :js-ffi
                    browser/clipboard-write-text! value
                    d! $ app.schema/Op :copy-visible cursor true
                    browser/set-timeout!
                      fn ()
                        fn-type $ Fn $ -> Unit
                        d! $ app.schema/Op :copy-visible cursor false
                      , 2000
                    , &unit
                , child & $ if visible?
                  [] $ div
                    {} $ :style $ {} (:position |absolute) (:bottom |120%)
                      :background-color $ hsl 0 0 30
                      :border $ str "|1px solid " $ hsl 0 0 70 (Some 0.5)
                      :color |white
                      :padding "|0 8px"
                      :font-size |12px
                    <> |Copied
                  []
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue) String respo.schema/Element (-> respo.schema/Component) (:features :js-ffi)
        'read-copy-cursor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-copy-cursor (states)
            match (&map:get states :cursor)
              (:some raw)
                decode-map-as raw $ List respo.schema/CoordKey
              (:none) ([])
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue)
            -> $ List respo.schema/CoordKey
        'read-copy-visible? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-copy-visible? (states)
            match (&map:get states :data)
              (:some data)
                match
                  try-decode-map-as data $ Map app.schema/StateValue app.schema/StateValue
                  (:ok data-map)
                    match (&map:get data-map :visible?)
                      (:some raw)
                        match (try-decode-map-as raw Bool)
                          (:ok visible) visible
                          (:err _) false
                      (:none) false
                  (:err _) (raise |Invalid-copy-indicator-state)
              (:none) false
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue) (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-visible-state)
            :code $ quote $ let
                bad? $ ref false
              assert= false $ read-copy-visible? $ {}
              assert= false $ read-copy-visible? $ {}
                :data $ {}
              assert= true $ read-copy-visible? $ {}
                :data $ {} $ :visible? true
              assert= false $ read-copy-visible? $ {}
                :data $ {} $ :visible? |wrong
              try
                read-copy-visible? $ {} $ :data |wrong
                fn (_) (reset! bad? true)
              assert= true @bad?
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.copied
          :require
            respo-ui.core :refer $ hsl
            respo.core :refer $ defcomp div <>
            js-ffi.browser :as browser
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'bundle-builds $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def bundle-builds (#{} |release |local-bundle)
          :examples $ []
          :schema $ quote $ Set String
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $
              get-env |mode
              , .unwrap-or |prod
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:storage |color-finder) (:dev-ui |http://localhost:8100/main.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main.css) (:cdn-url |http://cdn.tiye.me/color-finder/) (:cdn-folder |tiye.me:cdn/color-finder) (:title "|Color Finder") (:icon |http://cdn.tiye.me/logo/mvc-works.png) (:upload-folder |tiye.me:repo/chenyong/color-finder/)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
          :require $ app.util :refer $ get-env!
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!)
                  :timestamp $ date-now-snapshot
            render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            match
              browser/storage-get $ .unwrap $ get config/site :storage
              (:some raw)
                match
                  try-parse-cirru-edn-as raw $ Map app.schema/StateValue app.schema/StateValue
                  (:ok checked)
                    dispatch! $ schema/Op :hydrate-storage $ schema/read-store checked
                  (:err _) (raise |Cannot-parse-color-finder-storage)
              (:none) &unit
            render-app!
            listen-devtools! |k on-control!
            browser/set-before-unload! $ fn (e)
              browser/storage-set!
                  get config/site :storage
                  , .unwrap
                format-cirru-edn $ schema/write-store $ :store @*reel
            println "|App started."
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            .unwrap $ query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                (js-cast hud! (Fn String String (-> Unit) (:features :js-ffi)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit) (:features :js-ffi)))
                , |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*reel on-control!
              fn (op)
                fn-type $ Fn schema/Op $ -> Unit
                dispatch! op
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            reel.util :refer $ listen-devtools!
            app.config :as config
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            js-ffi.browser :as browser
            reel.typed :as typed
            respo.ffi.browser :refer $ query-selector
            js-ffi.shared :refer $ date-now-snapshot
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Category $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Category (:category String)
            :colors $ List app.schema/Color
          :examples $ []
          :schema $ quote StructDef
        'Color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Color (:value String) (:comment String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) (Map Tag Bool)
            :copy-visible (List respo.schema/CoordKey) Bool
            :content String
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResolvedOp app.schema/Op reel.typed/Control
          :examples $ []
          :schema $ quote UnionDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue (Option app.schema/StateValue) Bool Number String Tag Symbol (List app.schema/StateValue) (Set app.schema/StateValue) (Map app.schema/StateValue app.schema/StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
            :content $ Option String
            :extra $ Map app.schema/StateValue app.schema/StateValue
          :examples $ []
          :schema $ quote StructDef
        'background-colors $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def background-colors
            [] (Color :value |#323232 :comment "|主视觉配色，默认按钮背景色，侧边菜单选中背景色") (Color :value |#20335D :comment "|导航栏Logo背景色") (Color :value |#323232 :comment "|左侧导航栏背景色") (Color :value |#0E1524 :comment "|导航栏选中分类区域背景色") (Color :value |#DAEDFF :comment "|概览页面图形填充色")
          :examples $ []
          :schema $ quote $ List Color
        'border-colors $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def border-colors
            [] (Color :value |#D9D9D9 :comment "|选择框边框颜色") (Color :value |#E8E8E8 :comment "|分割线")
          :examples $ []
          :schema $ quote $ List Color
        'clear-copy-hints $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear-copy-hints (states)
            reduce
              range 0 (.len color-categories) 1
              , states $ fn (outer idx)
                let
                    category $ .unwrap $ nth color-categories idx
                  reduce
                    range 0
                      .len $ :colors category
                      , 1
                    , outer $ fn (current color-idx)
                      let
                          key $ str idx |+ color-idx
                        match (&map:get current key)
                          (:some branch-val)
                            match
                              try-decode-map-as branch-val $ Map respo.schema/CoordKey app.schema/StateValue
                              (:ok branch)
                                match (&map:get branch :data)
                                  (:some data-val)
                                    match
                                      try-decode-map-as data-val $ Map app.schema/StateValue app.schema/StateValue
                                      (:ok data-map)
                                        match (&map:get data-map :visible?)
                                          (:some vis-val)
                                            if
                                              .unwrap-or (try-decode-map-as vis-val Bool) false
                                              assoc current key $ assoc branch :data $ assoc data-map :visible? false
                                              , current
                                          (:none) current
                                      (:err _) current
                                  (:none) current
                              (:err _) current
                          (:none) current
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey StateValue)
            -> $ Map respo.schema/CoordKey StateValue
        'color-categories $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def color-categories
            [] (Category :category "|Background colors" :colors background-colors) (Category :category "|Border colors" :colors border-colors) (Category :category "|Font colors" :colors font-colors)
          :examples $ []
          :schema $ quote $ List Category
        'font-colors $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def font-colors
            [] (Color :value |#2C85DD :comment "|选中文字颜色") (Color :value |#323232 :comment "|主要文字") (Color :value |#6F6F6F :comment "|次要提示性文字") (Color :value |#979797 :comment "|面包屑导航") (Color :value |#BDBDBD :comment "|输入框提示文字") (Color :value |#ffffff :comment "|左侧导航栏区域选中文字颜色")
          :examples $ []
          :schema $ quote $ List Color
        'read-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-store (data)
            let
                data-map $ decode-map-as data $ Map app.schema/StateValue app.schema/StateValue
              match (&map:get data-map :states)
                (:some raw-states)
                  match
                    try-decode-map-as raw-states $ Map respo.schema/CoordKey app.schema/StateValue
                    (:ok raw-map)
                      let
                          states $ clear-copy-hints $ decode-map-as raw-map (Map respo.schema/CoordKey app.schema/StateValue)
                          extra $ &map:dissoc data-map :states
                        match (&map:get extra :content)
                          (:some raw-content)
                            match (try-decode-map-as raw-content String)
                              (:ok text)
                                Store :states states :content (Some text) :extra $ &map:dissoc extra :content
                              (:err _) (Store :states states :content None :extra extra)
                          (:none) (Store :states states :content None :extra extra)
                    (:err _) (raise |Invalid-stored-states)
                (:none) (raise |Missing-stored-states)
          :examples $ []
          :schema $ quote $ Fn (Map K V) (-> Store) (:generics K V)
          :tests $ []
            %{} 'TestEntry (:name |legacy-map-roundtrip)
              :code $ quote $ let
                  data $ {}
                    :states $ {}
                      :cursor $ [] |panel 2
                      |panel $ {} $ 2 ({})
                    |unknown 42
                    true |extension
                  with-legacy-content $ assoc data :content 7
                  with-text $ assoc data :content |saved
                assert= data $ write-store $ read-store data
                assert= with-legacy-content $ write-store $ read-store with-legacy-content
                assert= with-text $ write-store $ read-store with-text
              :tags $ #{} :unit
            %{} 'TestEntry (:name |clears-only-known-copy-hints)
              :code $ quote $ let
                  saved $ {}
                    :states $ {}
                      |0+0 $ {} $ :data
                        {} (:visible? true) (:other |kept)
                      |0+1 $ {} $ :data
                        {} $ :visible? false
                      |unknown $ {} $ :data
                        {} $ :visible? true
                    :extension |kept
                  expected $ {}
                    :states $ {}
                      |0+0 $ {} $ :data
                        {} (:visible? false) (:other |kept)
                      |0+1 $ {} $ :data
                        {} $ :visible? false
                      |unknown $ {} $ :data
                        {} $ :visible? true
                    :extension |kept
                assert= expected $ write-store $ read-store saved
              :tags $ #{} :unit
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states ({}) :content (Some |) :extra $ {}
          :examples $ []
          :schema $ quote Store
        'write-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-store (store)
            let
                data $ assoc (:extra store) :states $ :states store
              match (:content store)
                (:some content) (assoc data :content content)
                (:none) data
          :examples $ []
          :schema $ quote $ Fn Store
            -> $ Map StateValue StateValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.snippet $ %{} 'FileEntry
      :defs $ {} $ 'main!
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println $ join-string
              map (range 1000)
                fn (x) (str x)
              , |&&
            shared/console-clear!
            println $ * 2 4
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.snippet
          :require $ js-ffi.shared :as shared
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor state)
                assoc store :states $ decode-map-as
                  respo.cursor/update-state-tree (:states store) cursor state
                  Map respo.schema/CoordKey app.schema/StateValue
              (:copy-visible cursor visible?)
                recur store
                  app.schema/Op :states cursor $ {} $ :visible? visible?
                  , op-id op-time
              (:content value)
                -> store
                  assoc :content $ Some value
                  assoc :extra $ dissoc (:extra store) :content
              (:hydrate-storage value) value
          :examples $ []
          :schema $ quote $ Fn app.schema/Store Op String Number (-> app.schema/Store)
          :tests $ []
            %{} 'TestEntry (:name |content-operation)
              :code $ quote $ assert= (Some |hello)
                :content $ updater app.schema/store (Op :content |hello) |id 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |hydrate-operation)
              :code $ quote $ let
                  saved $ app.schema/read-store $ {}
                    :states $ {}
                    :content |saved
                assert= saved $ updater app.schema/store (Op :hydrate-storage saved) |id 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |states-operation)
              :code $ quote $ assert=
                Some $ respo.schema/state-value true
                respo.cursor/get-state-at
                  :states $ updater app.schema/store
                    Op :states ([] :copied)
                      {} $ :visible? true
                    , |id 0
                  [] :copied :data :visible?
              :tags $ #{} :unit
            %{} 'TestEntry (:name |typed-copy-visibility)
              :code $ quote $ let
                  cursor $ [] |0+0
                  shown $ updater app.schema/store (app.schema/Op :copy-visible cursor true) |id 0
                  hidden $ updater shown (app.schema/Op :copy-visible cursor false) |id 0
                assert=
                  Some $ respo.schema/state-value true
                  respo.cursor/get-state-at (:states shown) ([] |0+0 :data :visible?)
                assert=
                  Some $ respo.schema/state-value false
                  respo.cursor/get-state-at (:states hidden) ([] |0+0 :data :visible?)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |state-map-compat)
              :code $ quote $ let
                  empty-states $ :states app.schema/store
                  data $ {} $ :visible? true
                  existing $ assoc empty-states :outer $ {} (:other 3)
                assert=
                  respo.cursor/update-state-tree empty-states ([]) data
                  respo.cursor/update-state-map empty-states ([]) data
                assert=
                  respo.cursor/update-state-tree empty-states ([] :outer) data
                  respo.cursor/update-state-map empty-states ([] :outer) data
                assert=
                  respo.cursor/update-state-tree empty-states ([] :outer 1) data
                  respo.cursor/update-state-map empty-states ([] :outer 1) data
                assert=
                  respo.cursor/update-state-tree existing ([] :outer :nested) data
                  respo.cursor/update-state-map existing ([] :outer :nested) data
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require
            respo.cursor :refer $ update-state-map
            app.schema :refer $ Op
    'app.util $ %{} 'FileEntry
      :defs $ {} $ 'get-env!
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-env! (property) (get-env property)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Option String
            :features :env :io
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
