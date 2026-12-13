import { colorIcon as Sf, SittingDog as jf } from "../art.js";
var yo = { exports: {} }, wl = {}, go = { exports: {} }, we = {};
/**
 * @license React
 * react.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var rc;
function Nf() {
  if (rc) return we;
  rc = 1;
  var a = Symbol.for("react.element"), f = Symbol.for("react.portal"), u = Symbol.for("react.fragment"), x = Symbol.for("react.strict_mode"), k = Symbol.for("react.profiler"), S = Symbol.for("react.provider"), L = Symbol.for("react.context"), H = Symbol.for("react.forward_ref"), O = Symbol.for("react.suspense"), ne = Symbol.for("react.memo"), G = Symbol.for("react.lazy"), J = Symbol.iterator;
  function ue(c) {
    return c === null || typeof c != "object" ? null : (c = J && c[J] || c["@@iterator"], typeof c == "function" ? c : null);
  }
  var fe = { isMounted: function() {
    return !1;
  }, enqueueForceUpdate: function() {
  }, enqueueReplaceState: function() {
  }, enqueueSetState: function() {
  } }, I = Object.assign, q = {};
  function Z(c, h, y) {
    this.props = c, this.context = h, this.refs = q, this.updater = y || fe;
  }
  Z.prototype.isReactComponent = {}, Z.prototype.setState = function(c, h) {
    if (typeof c != "object" && typeof c != "function" && c != null) throw Error("setState(...): takes an object of state variables to update or a function which returns an object of state variables.");
    this.updater.enqueueSetState(this, c, h, "setState");
  }, Z.prototype.forceUpdate = function(c) {
    this.updater.enqueueForceUpdate(this, c, "forceUpdate");
  };
  function Ne() {
  }
  Ne.prototype = Z.prototype;
  function me(c, h, y) {
    this.props = c, this.context = h, this.refs = q, this.updater = y || fe;
  }
  var Re = me.prototype = new Ne();
  Re.constructor = me, I(Re, Z.prototype), Re.isPureReactComponent = !0;
  var ee = Array.isArray, V = Object.prototype.hasOwnProperty, ge = { current: null }, $ = { key: !0, ref: !0, __self: !0, __source: !0 };
  function E(c, h, y) {
    var j, N = {}, D = null, X = null;
    if (h != null) for (j in h.ref !== void 0 && (X = h.ref), h.key !== void 0 && (D = "" + h.key), h) V.call(h, j) && !$.hasOwnProperty(j) && (N[j] = h[j]);
    var re = arguments.length - 2;
    if (re === 1) N.children = y;
    else if (1 < re) {
      for (var b = Array(re), te = 0; te < re; te++) b[te] = arguments[te + 2];
      N.children = b;
    }
    if (c && c.defaultProps) for (j in re = c.defaultProps, re) N[j] === void 0 && (N[j] = re[j]);
    return { $$typeof: a, type: c, key: D, ref: X, props: N, _owner: ge.current };
  }
  function oe(c, h) {
    return { $$typeof: a, type: c.type, key: h, ref: c.ref, props: c.props, _owner: c._owner };
  }
  function Y(c) {
    return typeof c == "object" && c !== null && c.$$typeof === a;
  }
  function pe(c) {
    var h = { "=": "=0", ":": "=2" };
    return "$" + c.replace(/[=:]/g, function(y) {
      return h[y];
    });
  }
  var Ee = /\/+/g;
  function ve(c, h) {
    return typeof c == "object" && c !== null && c.key != null ? pe("" + c.key) : h.toString(36);
  }
  function ce(c, h, y, j, N) {
    var D = typeof c;
    (D === "undefined" || D === "boolean") && (c = null);
    var X = !1;
    if (c === null) X = !0;
    else switch (D) {
      case "string":
      case "number":
        X = !0;
        break;
      case "object":
        switch (c.$$typeof) {
          case a:
          case f:
            X = !0;
        }
    }
    if (X) return X = c, N = N(X), c = j === "" ? "." + ve(X, 0) : j, ee(N) ? (y = "", c != null && (y = c.replace(Ee, "$&/") + "/"), ce(N, h, y, "", function(te) {
      return te;
    })) : N != null && (Y(N) && (N = oe(N, y + (!N.key || X && X.key === N.key ? "" : ("" + N.key).replace(Ee, "$&/") + "/") + c)), h.push(N)), 1;
    if (X = 0, j = j === "" ? "." : j + ":", ee(c)) for (var re = 0; re < c.length; re++) {
      D = c[re];
      var b = j + ve(D, re);
      X += ce(D, h, y, b, N);
    }
    else if (b = ue(c), typeof b == "function") for (c = b.call(c), re = 0; !(D = c.next()).done; ) D = D.value, b = j + ve(D, re++), X += ce(D, h, y, b, N);
    else if (D === "object") throw h = String(c), Error("Objects are not valid as a React child (found: " + (h === "[object Object]" ? "object with keys {" + Object.keys(c).join(", ") + "}" : h) + "). If you meant to render a collection of children, use an array instead.");
    return X;
  }
  function Me(c, h, y) {
    if (c == null) return c;
    var j = [], N = 0;
    return ce(c, j, "", "", function(D) {
      return h.call(y, D, N++);
    }), j;
  }
  function _e(c) {
    if (c._status === -1) {
      var h = c._result;
      h = h(), h.then(function(y) {
        (c._status === 0 || c._status === -1) && (c._status = 1, c._result = y);
      }, function(y) {
        (c._status === 0 || c._status === -1) && (c._status = 2, c._result = y);
      }), c._status === -1 && (c._status = 0, c._result = h);
    }
    if (c._status === 1) return c._result.default;
    throw c._result;
  }
  var se = { current: null }, P = { transition: null }, Q = { ReactCurrentDispatcher: se, ReactCurrentBatchConfig: P, ReactCurrentOwner: ge };
  function z() {
    throw Error("act(...) is not supported in production builds of React.");
  }
  return we.Children = { map: Me, forEach: function(c, h, y) {
    Me(c, function() {
      h.apply(this, arguments);
    }, y);
  }, count: function(c) {
    var h = 0;
    return Me(c, function() {
      h++;
    }), h;
  }, toArray: function(c) {
    return Me(c, function(h) {
      return h;
    }) || [];
  }, only: function(c) {
    if (!Y(c)) throw Error("React.Children.only expected to receive a single React element child.");
    return c;
  } }, we.Component = Z, we.Fragment = u, we.Profiler = k, we.PureComponent = me, we.StrictMode = x, we.Suspense = O, we.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED = Q, we.act = z, we.cloneElement = function(c, h, y) {
    if (c == null) throw Error("React.cloneElement(...): The argument must be a React element, but you passed " + c + ".");
    var j = I({}, c.props), N = c.key, D = c.ref, X = c._owner;
    if (h != null) {
      if (h.ref !== void 0 && (D = h.ref, X = ge.current), h.key !== void 0 && (N = "" + h.key), c.type && c.type.defaultProps) var re = c.type.defaultProps;
      for (b in h) V.call(h, b) && !$.hasOwnProperty(b) && (j[b] = h[b] === void 0 && re !== void 0 ? re[b] : h[b]);
    }
    var b = arguments.length - 2;
    if (b === 1) j.children = y;
    else if (1 < b) {
      re = Array(b);
      for (var te = 0; te < b; te++) re[te] = arguments[te + 2];
      j.children = re;
    }
    return { $$typeof: a, type: c.type, key: N, ref: D, props: j, _owner: X };
  }, we.createContext = function(c) {
    return c = { $$typeof: L, _currentValue: c, _currentValue2: c, _threadCount: 0, Provider: null, Consumer: null, _defaultValue: null, _globalName: null }, c.Provider = { $$typeof: S, _context: c }, c.Consumer = c;
  }, we.createElement = E, we.createFactory = function(c) {
    var h = E.bind(null, c);
    return h.type = c, h;
  }, we.createRef = function() {
    return { current: null };
  }, we.forwardRef = function(c) {
    return { $$typeof: H, render: c };
  }, we.isValidElement = Y, we.lazy = function(c) {
    return { $$typeof: G, _payload: { _status: -1, _result: c }, _init: _e };
  }, we.memo = function(c, h) {
    return { $$typeof: ne, type: c, compare: h === void 0 ? null : h };
  }, we.startTransition = function(c) {
    var h = P.transition;
    P.transition = {};
    try {
      c();
    } finally {
      P.transition = h;
    }
  }, we.unstable_act = z, we.useCallback = function(c, h) {
    return se.current.useCallback(c, h);
  }, we.useContext = function(c) {
    return se.current.useContext(c);
  }, we.useDebugValue = function() {
  }, we.useDeferredValue = function(c) {
    return se.current.useDeferredValue(c);
  }, we.useEffect = function(c, h) {
    return se.current.useEffect(c, h);
  }, we.useId = function() {
    return se.current.useId();
  }, we.useImperativeHandle = function(c, h, y) {
    return se.current.useImperativeHandle(c, h, y);
  }, we.useInsertionEffect = function(c, h) {
    return se.current.useInsertionEffect(c, h);
  }, we.useLayoutEffect = function(c, h) {
    return se.current.useLayoutEffect(c, h);
  }, we.useMemo = function(c, h) {
    return se.current.useMemo(c, h);
  }, we.useReducer = function(c, h, y) {
    return se.current.useReducer(c, h, y);
  }, we.useRef = function(c) {
    return se.current.useRef(c);
  }, we.useState = function(c) {
    return se.current.useState(c);
  }, we.useSyncExternalStore = function(c, h, y) {
    return se.current.useSyncExternalStore(c, h, y);
  }, we.useTransition = function() {
    return se.current.useTransition();
  }, we.version = "18.3.1", we;
}
var lc;
function Po() {
  return lc || (lc = 1, go.exports = Nf()), go.exports;
}
/**
 * @license React
 * react-jsx-runtime.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var ic;
function Ef() {
  if (ic) return wl;
  ic = 1;
  var a = Po(), f = Symbol.for("react.element"), u = Symbol.for("react.fragment"), x = Object.prototype.hasOwnProperty, k = a.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED.ReactCurrentOwner, S = { key: !0, ref: !0, __self: !0, __source: !0 };
  function L(H, O, ne) {
    var G, J = {}, ue = null, fe = null;
    ne !== void 0 && (ue = "" + ne), O.key !== void 0 && (ue = "" + O.key), O.ref !== void 0 && (fe = O.ref);
    for (G in O) x.call(O, G) && !S.hasOwnProperty(G) && (J[G] = O[G]);
    if (H && H.defaultProps) for (G in O = H.defaultProps, O) J[G] === void 0 && (J[G] = O[G]);
    return { $$typeof: f, type: H, key: ue, ref: fe, props: J, _owner: k.current };
  }
  return wl.Fragment = u, wl.jsx = L, wl.jsxs = L, wl;
}
var sc;
function _f() {
  return sc || (sc = 1, yo.exports = Ef()), yo.exports;
}
var s = _f(), T = Po(), Mi = {}, wo = { exports: {} }, Et = {}, xo = { exports: {} }, ko = {};
/**
 * @license React
 * scheduler.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var oc;
function Cf() {
  return oc || (oc = 1, (function(a) {
    function f(P, Q) {
      var z = P.length;
      P.push(Q);
      e: for (; 0 < z; ) {
        var c = z - 1 >>> 1, h = P[c];
        if (0 < k(h, Q)) P[c] = Q, P[z] = h, z = c;
        else break e;
      }
    }
    function u(P) {
      return P.length === 0 ? null : P[0];
    }
    function x(P) {
      if (P.length === 0) return null;
      var Q = P[0], z = P.pop();
      if (z !== Q) {
        P[0] = z;
        e: for (var c = 0, h = P.length, y = h >>> 1; c < y; ) {
          var j = 2 * (c + 1) - 1, N = P[j], D = j + 1, X = P[D];
          if (0 > k(N, z)) D < h && 0 > k(X, N) ? (P[c] = X, P[D] = z, c = D) : (P[c] = N, P[j] = z, c = j);
          else if (D < h && 0 > k(X, z)) P[c] = X, P[D] = z, c = D;
          else break e;
        }
      }
      return Q;
    }
    function k(P, Q) {
      var z = P.sortIndex - Q.sortIndex;
      return z !== 0 ? z : P.id - Q.id;
    }
    if (typeof performance == "object" && typeof performance.now == "function") {
      var S = performance;
      a.unstable_now = function() {
        return S.now();
      };
    } else {
      var L = Date, H = L.now();
      a.unstable_now = function() {
        return L.now() - H;
      };
    }
    var O = [], ne = [], G = 1, J = null, ue = 3, fe = !1, I = !1, q = !1, Z = typeof setTimeout == "function" ? setTimeout : null, Ne = typeof clearTimeout == "function" ? clearTimeout : null, me = typeof setImmediate < "u" ? setImmediate : null;
    typeof navigator < "u" && navigator.scheduling !== void 0 && navigator.scheduling.isInputPending !== void 0 && navigator.scheduling.isInputPending.bind(navigator.scheduling);
    function Re(P) {
      for (var Q = u(ne); Q !== null; ) {
        if (Q.callback === null) x(ne);
        else if (Q.startTime <= P) x(ne), Q.sortIndex = Q.expirationTime, f(O, Q);
        else break;
        Q = u(ne);
      }
    }
    function ee(P) {
      if (q = !1, Re(P), !I) if (u(O) !== null) I = !0, _e(V);
      else {
        var Q = u(ne);
        Q !== null && se(ee, Q.startTime - P);
      }
    }
    function V(P, Q) {
      I = !1, q && (q = !1, Ne(E), E = -1), fe = !0;
      var z = ue;
      try {
        for (Re(Q), J = u(O); J !== null && (!(J.expirationTime > Q) || P && !pe()); ) {
          var c = J.callback;
          if (typeof c == "function") {
            J.callback = null, ue = J.priorityLevel;
            var h = c(J.expirationTime <= Q);
            Q = a.unstable_now(), typeof h == "function" ? J.callback = h : J === u(O) && x(O), Re(Q);
          } else x(O);
          J = u(O);
        }
        if (J !== null) var y = !0;
        else {
          var j = u(ne);
          j !== null && se(ee, j.startTime - Q), y = !1;
        }
        return y;
      } finally {
        J = null, ue = z, fe = !1;
      }
    }
    var ge = !1, $ = null, E = -1, oe = 5, Y = -1;
    function pe() {
      return !(a.unstable_now() - Y < oe);
    }
    function Ee() {
      if ($ !== null) {
        var P = a.unstable_now();
        Y = P;
        var Q = !0;
        try {
          Q = $(!0, P);
        } finally {
          Q ? ve() : (ge = !1, $ = null);
        }
      } else ge = !1;
    }
    var ve;
    if (typeof me == "function") ve = function() {
      me(Ee);
    };
    else if (typeof MessageChannel < "u") {
      var ce = new MessageChannel(), Me = ce.port2;
      ce.port1.onmessage = Ee, ve = function() {
        Me.postMessage(null);
      };
    } else ve = function() {
      Z(Ee, 0);
    };
    function _e(P) {
      $ = P, ge || (ge = !0, ve());
    }
    function se(P, Q) {
      E = Z(function() {
        P(a.unstable_now());
      }, Q);
    }
    a.unstable_IdlePriority = 5, a.unstable_ImmediatePriority = 1, a.unstable_LowPriority = 4, a.unstable_NormalPriority = 3, a.unstable_Profiling = null, a.unstable_UserBlockingPriority = 2, a.unstable_cancelCallback = function(P) {
      P.callback = null;
    }, a.unstable_continueExecution = function() {
      I || fe || (I = !0, _e(V));
    }, a.unstable_forceFrameRate = function(P) {
      0 > P || 125 < P ? console.error("forceFrameRate takes a positive int between 0 and 125, forcing frame rates higher than 125 fps is not supported") : oe = 0 < P ? Math.floor(1e3 / P) : 5;
    }, a.unstable_getCurrentPriorityLevel = function() {
      return ue;
    }, a.unstable_getFirstCallbackNode = function() {
      return u(O);
    }, a.unstable_next = function(P) {
      switch (ue) {
        case 1:
        case 2:
        case 3:
          var Q = 3;
          break;
        default:
          Q = ue;
      }
      var z = ue;
      ue = Q;
      try {
        return P();
      } finally {
        ue = z;
      }
    }, a.unstable_pauseExecution = function() {
    }, a.unstable_requestPaint = function() {
    }, a.unstable_runWithPriority = function(P, Q) {
      switch (P) {
        case 1:
        case 2:
        case 3:
        case 4:
        case 5:
          break;
        default:
          P = 3;
      }
      var z = ue;
      ue = P;
      try {
        return Q();
      } finally {
        ue = z;
      }
    }, a.unstable_scheduleCallback = function(P, Q, z) {
      var c = a.unstable_now();
      switch (typeof z == "object" && z !== null ? (z = z.delay, z = typeof z == "number" && 0 < z ? c + z : c) : z = c, P) {
        case 1:
          var h = -1;
          break;
        case 2:
          h = 250;
          break;
        case 5:
          h = 1073741823;
          break;
        case 4:
          h = 1e4;
          break;
        default:
          h = 5e3;
      }
      return h = z + h, P = { id: G++, callback: Q, priorityLevel: P, startTime: z, expirationTime: h, sortIndex: -1 }, z > c ? (P.sortIndex = z, f(ne, P), u(O) === null && P === u(ne) && (q ? (Ne(E), E = -1) : q = !0, se(ee, z - c))) : (P.sortIndex = h, f(O, P), I || fe || (I = !0, _e(V))), P;
    }, a.unstable_shouldYield = pe, a.unstable_wrapCallback = function(P) {
      var Q = ue;
      return function() {
        var z = ue;
        ue = Q;
        try {
          return P.apply(this, arguments);
        } finally {
          ue = z;
        }
      };
    };
  })(ko)), ko;
}
var ac;
function Rf() {
  return ac || (ac = 1, xo.exports = Cf()), xo.exports;
}
/**
 * @license React
 * react-dom.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var uc;
function Mf() {
  if (uc) return Et;
  uc = 1;
  var a = Po(), f = Rf();
  function u(e) {
    for (var t = "https://reactjs.org/docs/error-decoder.html?invariant=" + e, n = 1; n < arguments.length; n++) t += "&args[]=" + encodeURIComponent(arguments[n]);
    return "Minified React error #" + e + "; visit " + t + " for the full message or use the non-minified dev environment for full errors and additional helpful warnings.";
  }
  var x = /* @__PURE__ */ new Set(), k = {};
  function S(e, t) {
    L(e, t), L(e + "Capture", t);
  }
  function L(e, t) {
    for (k[e] = t, e = 0; e < t.length; e++) x.add(t[e]);
  }
  var H = !(typeof window > "u" || typeof window.document > "u" || typeof window.document.createElement > "u"), O = Object.prototype.hasOwnProperty, ne = /^[:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD][:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD\-.0-9\u00B7\u0300-\u036F\u203F-\u2040]*$/, G = {}, J = {};
  function ue(e) {
    return O.call(J, e) ? !0 : O.call(G, e) ? !1 : ne.test(e) ? J[e] = !0 : (G[e] = !0, !1);
  }
  function fe(e, t, n, r) {
    if (n !== null && n.type === 0) return !1;
    switch (typeof t) {
      case "function":
      case "symbol":
        return !0;
      case "boolean":
        return r ? !1 : n !== null ? !n.acceptsBooleans : (e = e.toLowerCase().slice(0, 5), e !== "data-" && e !== "aria-");
      default:
        return !1;
    }
  }
  function I(e, t, n, r) {
    if (t === null || typeof t > "u" || fe(e, t, n, r)) return !0;
    if (r) return !1;
    if (n !== null) switch (n.type) {
      case 3:
        return !t;
      case 4:
        return t === !1;
      case 5:
        return isNaN(t);
      case 6:
        return isNaN(t) || 1 > t;
    }
    return !1;
  }
  function q(e, t, n, r, l, i, o) {
    this.acceptsBooleans = t === 2 || t === 3 || t === 4, this.attributeName = r, this.attributeNamespace = l, this.mustUseProperty = n, this.propertyName = e, this.type = t, this.sanitizeURL = i, this.removeEmptyString = o;
  }
  var Z = {};
  "children dangerouslySetInnerHTML defaultValue defaultChecked innerHTML suppressContentEditableWarning suppressHydrationWarning style".split(" ").forEach(function(e) {
    Z[e] = new q(e, 0, !1, e, null, !1, !1);
  }), [["acceptCharset", "accept-charset"], ["className", "class"], ["htmlFor", "for"], ["httpEquiv", "http-equiv"]].forEach(function(e) {
    var t = e[0];
    Z[t] = new q(t, 1, !1, e[1], null, !1, !1);
  }), ["contentEditable", "draggable", "spellCheck", "value"].forEach(function(e) {
    Z[e] = new q(e, 2, !1, e.toLowerCase(), null, !1, !1);
  }), ["autoReverse", "externalResourcesRequired", "focusable", "preserveAlpha"].forEach(function(e) {
    Z[e] = new q(e, 2, !1, e, null, !1, !1);
  }), "allowFullScreen async autoFocus autoPlay controls default defer disabled disablePictureInPicture disableRemotePlayback formNoValidate hidden loop noModule noValidate open playsInline readOnly required reversed scoped seamless itemScope".split(" ").forEach(function(e) {
    Z[e] = new q(e, 3, !1, e.toLowerCase(), null, !1, !1);
  }), ["checked", "multiple", "muted", "selected"].forEach(function(e) {
    Z[e] = new q(e, 3, !0, e, null, !1, !1);
  }), ["capture", "download"].forEach(function(e) {
    Z[e] = new q(e, 4, !1, e, null, !1, !1);
  }), ["cols", "rows", "size", "span"].forEach(function(e) {
    Z[e] = new q(e, 6, !1, e, null, !1, !1);
  }), ["rowSpan", "start"].forEach(function(e) {
    Z[e] = new q(e, 5, !1, e.toLowerCase(), null, !1, !1);
  });
  var Ne = /[\-:]([a-z])/g;
  function me(e) {
    return e[1].toUpperCase();
  }
  "accent-height alignment-baseline arabic-form baseline-shift cap-height clip-path clip-rule color-interpolation color-interpolation-filters color-profile color-rendering dominant-baseline enable-background fill-opacity fill-rule flood-color flood-opacity font-family font-size font-size-adjust font-stretch font-style font-variant font-weight glyph-name glyph-orientation-horizontal glyph-orientation-vertical horiz-adv-x horiz-origin-x image-rendering letter-spacing lighting-color marker-end marker-mid marker-start overline-position overline-thickness paint-order panose-1 pointer-events rendering-intent shape-rendering stop-color stop-opacity strikethrough-position strikethrough-thickness stroke-dasharray stroke-dashoffset stroke-linecap stroke-linejoin stroke-miterlimit stroke-opacity stroke-width text-anchor text-decoration text-rendering underline-position underline-thickness unicode-bidi unicode-range units-per-em v-alphabetic v-hanging v-ideographic v-mathematical vector-effect vert-adv-y vert-origin-x vert-origin-y word-spacing writing-mode xmlns:xlink x-height".split(" ").forEach(function(e) {
    var t = e.replace(
      Ne,
      me
    );
    Z[t] = new q(t, 1, !1, e, null, !1, !1);
  }), "xlink:actuate xlink:arcrole xlink:role xlink:show xlink:title xlink:type".split(" ").forEach(function(e) {
    var t = e.replace(Ne, me);
    Z[t] = new q(t, 1, !1, e, "http://www.w3.org/1999/xlink", !1, !1);
  }), ["xml:base", "xml:lang", "xml:space"].forEach(function(e) {
    var t = e.replace(Ne, me);
    Z[t] = new q(t, 1, !1, e, "http://www.w3.org/XML/1998/namespace", !1, !1);
  }), ["tabIndex", "crossOrigin"].forEach(function(e) {
    Z[e] = new q(e, 1, !1, e.toLowerCase(), null, !1, !1);
  }), Z.xlinkHref = new q("xlinkHref", 1, !1, "xlink:href", "http://www.w3.org/1999/xlink", !0, !1), ["src", "href", "action", "formAction"].forEach(function(e) {
    Z[e] = new q(e, 1, !1, e.toLowerCase(), null, !0, !0);
  });
  function Re(e, t, n, r) {
    var l = Z.hasOwnProperty(t) ? Z[t] : null;
    (l !== null ? l.type !== 0 : r || !(2 < t.length) || t[0] !== "o" && t[0] !== "O" || t[1] !== "n" && t[1] !== "N") && (I(t, n, l, r) && (n = null), r || l === null ? ue(t) && (n === null ? e.removeAttribute(t) : e.setAttribute(t, "" + n)) : l.mustUseProperty ? e[l.propertyName] = n === null ? l.type === 3 ? !1 : "" : n : (t = l.attributeName, r = l.attributeNamespace, n === null ? e.removeAttribute(t) : (l = l.type, n = l === 3 || l === 4 && n === !0 ? "" : "" + n, r ? e.setAttributeNS(r, t, n) : e.setAttribute(t, n))));
  }
  var ee = a.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED, V = Symbol.for("react.element"), ge = Symbol.for("react.portal"), $ = Symbol.for("react.fragment"), E = Symbol.for("react.strict_mode"), oe = Symbol.for("react.profiler"), Y = Symbol.for("react.provider"), pe = Symbol.for("react.context"), Ee = Symbol.for("react.forward_ref"), ve = Symbol.for("react.suspense"), ce = Symbol.for("react.suspense_list"), Me = Symbol.for("react.memo"), _e = Symbol.for("react.lazy"), se = Symbol.for("react.offscreen"), P = Symbol.iterator;
  function Q(e) {
    return e === null || typeof e != "object" ? null : (e = P && e[P] || e["@@iterator"], typeof e == "function" ? e : null);
  }
  var z = Object.assign, c;
  function h(e) {
    if (c === void 0) try {
      throw Error();
    } catch (n) {
      var t = n.stack.trim().match(/\n( *(at )?)/);
      c = t && t[1] || "";
    }
    return `
` + c + e;
  }
  var y = !1;
  function j(e, t) {
    if (!e || y) return "";
    y = !0;
    var n = Error.prepareStackTrace;
    Error.prepareStackTrace = void 0;
    try {
      if (t) if (t = function() {
        throw Error();
      }, Object.defineProperty(t.prototype, "props", { set: function() {
        throw Error();
      } }), typeof Reflect == "object" && Reflect.construct) {
        try {
          Reflect.construct(t, []);
        } catch (w) {
          var r = w;
        }
        Reflect.construct(e, [], t);
      } else {
        try {
          t.call();
        } catch (w) {
          r = w;
        }
        e.call(t.prototype);
      }
      else {
        try {
          throw Error();
        } catch (w) {
          r = w;
        }
        e();
      }
    } catch (w) {
      if (w && r && typeof w.stack == "string") {
        for (var l = w.stack.split(`
`), i = r.stack.split(`
`), o = l.length - 1, d = i.length - 1; 1 <= o && 0 <= d && l[o] !== i[d]; ) d--;
        for (; 1 <= o && 0 <= d; o--, d--) if (l[o] !== i[d]) {
          if (o !== 1 || d !== 1)
            do
              if (o--, d--, 0 > d || l[o] !== i[d]) {
                var p = `
` + l[o].replace(" at new ", " at ");
                return e.displayName && p.includes("<anonymous>") && (p = p.replace("<anonymous>", e.displayName)), p;
              }
            while (1 <= o && 0 <= d);
          break;
        }
      }
    } finally {
      y = !1, Error.prepareStackTrace = n;
    }
    return (e = e ? e.displayName || e.name : "") ? h(e) : "";
  }
  function N(e) {
    switch (e.tag) {
      case 5:
        return h(e.type);
      case 16:
        return h("Lazy");
      case 13:
        return h("Suspense");
      case 19:
        return h("SuspenseList");
      case 0:
      case 2:
      case 15:
        return e = j(e.type, !1), e;
      case 11:
        return e = j(e.type.render, !1), e;
      case 1:
        return e = j(e.type, !0), e;
      default:
        return "";
    }
  }
  function D(e) {
    if (e == null) return null;
    if (typeof e == "function") return e.displayName || e.name || null;
    if (typeof e == "string") return e;
    switch (e) {
      case $:
        return "Fragment";
      case ge:
        return "Portal";
      case oe:
        return "Profiler";
      case E:
        return "StrictMode";
      case ve:
        return "Suspense";
      case ce:
        return "SuspenseList";
    }
    if (typeof e == "object") switch (e.$$typeof) {
      case pe:
        return (e.displayName || "Context") + ".Consumer";
      case Y:
        return (e._context.displayName || "Context") + ".Provider";
      case Ee:
        var t = e.render;
        return e = e.displayName, e || (e = t.displayName || t.name || "", e = e !== "" ? "ForwardRef(" + e + ")" : "ForwardRef"), e;
      case Me:
        return t = e.displayName || null, t !== null ? t : D(e.type) || "Memo";
      case _e:
        t = e._payload, e = e._init;
        try {
          return D(e(t));
        } catch {
        }
    }
    return null;
  }
  function X(e) {
    var t = e.type;
    switch (e.tag) {
      case 24:
        return "Cache";
      case 9:
        return (t.displayName || "Context") + ".Consumer";
      case 10:
        return (t._context.displayName || "Context") + ".Provider";
      case 18:
        return "DehydratedFragment";
      case 11:
        return e = t.render, e = e.displayName || e.name || "", t.displayName || (e !== "" ? "ForwardRef(" + e + ")" : "ForwardRef");
      case 7:
        return "Fragment";
      case 5:
        return t;
      case 4:
        return "Portal";
      case 3:
        return "Root";
      case 6:
        return "Text";
      case 16:
        return D(t);
      case 8:
        return t === E ? "StrictMode" : "Mode";
      case 22:
        return "Offscreen";
      case 12:
        return "Profiler";
      case 21:
        return "Scope";
      case 13:
        return "Suspense";
      case 19:
        return "SuspenseList";
      case 25:
        return "TracingMarker";
      case 1:
      case 0:
      case 17:
      case 2:
      case 14:
      case 15:
        if (typeof t == "function") return t.displayName || t.name || null;
        if (typeof t == "string") return t;
    }
    return null;
  }
  function re(e) {
    switch (typeof e) {
      case "boolean":
      case "number":
      case "string":
      case "undefined":
        return e;
      case "object":
        return e;
      default:
        return "";
    }
  }
  function b(e) {
    var t = e.type;
    return (e = e.nodeName) && e.toLowerCase() === "input" && (t === "checkbox" || t === "radio");
  }
  function te(e) {
    var t = b(e) ? "checked" : "value", n = Object.getOwnPropertyDescriptor(e.constructor.prototype, t), r = "" + e[t];
    if (!e.hasOwnProperty(t) && typeof n < "u" && typeof n.get == "function" && typeof n.set == "function") {
      var l = n.get, i = n.set;
      return Object.defineProperty(e, t, { configurable: !0, get: function() {
        return l.call(this);
      }, set: function(o) {
        r = "" + o, i.call(this, o);
      } }), Object.defineProperty(e, t, { enumerable: n.enumerable }), { getValue: function() {
        return r;
      }, setValue: function(o) {
        r = "" + o;
      }, stopTracking: function() {
        e._valueTracker = null, delete e[t];
      } };
    }
  }
  function he(e) {
    e._valueTracker || (e._valueTracker = te(e));
  }
  function xe(e) {
    if (!e) return !1;
    var t = e._valueTracker;
    if (!t) return !0;
    var n = t.getValue(), r = "";
    return e && (r = b(e) ? e.checked ? "true" : "false" : e.value), e = r, e !== n ? (t.setValue(e), !0) : !1;
  }
  function ze(e) {
    if (e = e || (typeof document < "u" ? document : void 0), typeof e > "u") return null;
    try {
      return e.activeElement || e.body;
    } catch {
      return e.body;
    }
  }
  function Ge(e, t) {
    var n = t.checked;
    return z({}, t, { defaultChecked: void 0, defaultValue: void 0, value: void 0, checked: n ?? e._wrapperState.initialChecked });
  }
  function Pe(e, t) {
    var n = t.defaultValue == null ? "" : t.defaultValue, r = t.checked != null ? t.checked : t.defaultChecked;
    n = re(t.value != null ? t.value : n), e._wrapperState = { initialChecked: r, initialValue: n, controlled: t.type === "checkbox" || t.type === "radio" ? t.checked != null : t.value != null };
  }
  function sn(e, t) {
    t = t.checked, t != null && Re(e, "checked", t, !1);
  }
  function Oe(e, t) {
    sn(e, t);
    var n = re(t.value), r = t.type;
    if (n != null) r === "number" ? (n === 0 && e.value === "" || e.value != n) && (e.value = "" + n) : e.value !== "" + n && (e.value = "" + n);
    else if (r === "submit" || r === "reset") {
      e.removeAttribute("value");
      return;
    }
    t.hasOwnProperty("value") ? Ie(e, t.type, n) : t.hasOwnProperty("defaultValue") && Ie(e, t.type, re(t.defaultValue)), t.checked == null && t.defaultChecked != null && (e.defaultChecked = !!t.defaultChecked);
  }
  function rt(e, t, n) {
    if (t.hasOwnProperty("value") || t.hasOwnProperty("defaultValue")) {
      var r = t.type;
      if (!(r !== "submit" && r !== "reset" || t.value !== void 0 && t.value !== null)) return;
      t = "" + e._wrapperState.initialValue, n || t === e.value || (e.value = t), e.defaultValue = t;
    }
    n = e.name, n !== "" && (e.name = ""), e.defaultChecked = !!e._wrapperState.initialChecked, n !== "" && (e.name = n);
  }
  function Ie(e, t, n) {
    (t !== "number" || ze(e.ownerDocument) !== e) && (n == null ? e.defaultValue = "" + e._wrapperState.initialValue : e.defaultValue !== "" + n && (e.defaultValue = "" + n));
  }
  var ke = Array.isArray;
  function mt(e, t, n, r) {
    if (e = e.options, t) {
      t = {};
      for (var l = 0; l < n.length; l++) t["$" + n[l]] = !0;
      for (n = 0; n < e.length; n++) l = t.hasOwnProperty("$" + e[n].value), e[n].selected !== l && (e[n].selected = l), l && r && (e[n].defaultSelected = !0);
    } else {
      for (n = "" + re(n), t = null, l = 0; l < e.length; l++) {
        if (e[l].value === n) {
          e[l].selected = !0, r && (e[l].defaultSelected = !0);
          return;
        }
        t !== null || e[l].disabled || (t = e[l]);
      }
      t !== null && (t.selected = !0);
    }
  }
  function _t(e, t) {
    if (t.dangerouslySetInnerHTML != null) throw Error(u(91));
    return z({}, t, { value: void 0, defaultValue: void 0, children: "" + e._wrapperState.initialValue });
  }
  function $t(e, t) {
    var n = t.value;
    if (n == null) {
      if (n = t.children, t = t.defaultValue, n != null) {
        if (t != null) throw Error(u(92));
        if (ke(n)) {
          if (1 < n.length) throw Error(u(93));
          n = n[0];
        }
        t = n;
      }
      t == null && (t = ""), n = t;
    }
    e._wrapperState = { initialValue: re(n) };
  }
  function Ut(e, t) {
    var n = re(t.value), r = re(t.defaultValue);
    n != null && (n = "" + n, n !== e.value && (e.value = n), t.defaultValue == null && e.defaultValue !== n && (e.defaultValue = n)), r != null && (e.defaultValue = "" + r);
  }
  function on(e) {
    var t = e.textContent;
    t === e._wrapperState.initialValue && t !== "" && t !== null && (e.value = t);
  }
  function vt(e) {
    switch (e) {
      case "svg":
        return "http://www.w3.org/2000/svg";
      case "math":
        return "http://www.w3.org/1998/Math/MathML";
      default:
        return "http://www.w3.org/1999/xhtml";
    }
  }
  function an(e, t) {
    return e == null || e === "http://www.w3.org/1999/xhtml" ? vt(t) : e === "http://www.w3.org/2000/svg" && t === "foreignObject" ? "http://www.w3.org/1999/xhtml" : e;
  }
  var Zt, kn = (function(e) {
    return typeof MSApp < "u" && MSApp.execUnsafeLocalFunction ? function(t, n, r, l) {
      MSApp.execUnsafeLocalFunction(function() {
        return e(t, n, r, l);
      });
    } : e;
  })(function(e, t) {
    if (e.namespaceURI !== "http://www.w3.org/2000/svg" || "innerHTML" in e) e.innerHTML = t;
    else {
      for (Zt = Zt || document.createElement("div"), Zt.innerHTML = "<svg>" + t.valueOf().toString() + "</svg>", t = Zt.firstChild; e.firstChild; ) e.removeChild(e.firstChild);
      for (; t.firstChild; ) e.appendChild(t.firstChild);
    }
  });
  function lt(e, t) {
    if (t) {
      var n = e.firstChild;
      if (n && n === e.lastChild && n.nodeType === 3) {
        n.nodeValue = t;
        return;
      }
    }
    e.textContent = t;
  }
  var qt = {
    animationIterationCount: !0,
    aspectRatio: !0,
    borderImageOutset: !0,
    borderImageSlice: !0,
    borderImageWidth: !0,
    boxFlex: !0,
    boxFlexGroup: !0,
    boxOrdinalGroup: !0,
    columnCount: !0,
    columns: !0,
    flex: !0,
    flexGrow: !0,
    flexPositive: !0,
    flexShrink: !0,
    flexNegative: !0,
    flexOrder: !0,
    gridArea: !0,
    gridRow: !0,
    gridRowEnd: !0,
    gridRowSpan: !0,
    gridRowStart: !0,
    gridColumn: !0,
    gridColumnEnd: !0,
    gridColumnSpan: !0,
    gridColumnStart: !0,
    fontWeight: !0,
    lineClamp: !0,
    lineHeight: !0,
    opacity: !0,
    order: !0,
    orphans: !0,
    tabSize: !0,
    widows: !0,
    zIndex: !0,
    zoom: !0,
    fillOpacity: !0,
    floodOpacity: !0,
    stopOpacity: !0,
    strokeDasharray: !0,
    strokeDashoffset: !0,
    strokeMiterlimit: !0,
    strokeOpacity: !0,
    strokeWidth: !0
  }, Oi = ["Webkit", "ms", "Moz", "O"];
  Object.keys(qt).forEach(function(e) {
    Oi.forEach(function(t) {
      t = t + e.charAt(0).toUpperCase() + e.substring(1), qt[t] = qt[e];
    });
  });
  function Or(e, t, n) {
    return t == null || typeof t == "boolean" || t === "" ? "" : n || typeof t != "number" || t === 0 || qt.hasOwnProperty(e) && qt[e] ? ("" + t).trim() : t + "px";
  }
  function un(e, t) {
    e = e.style;
    for (var n in t) if (t.hasOwnProperty(n)) {
      var r = n.indexOf("--") === 0, l = Or(n, t[n], r);
      n === "float" && (n = "cssFloat"), r ? e.setProperty(n, l) : e[n] = l;
    }
  }
  var Hn = z({ menuitem: !0 }, { area: !0, base: !0, br: !0, col: !0, embed: !0, hr: !0, img: !0, input: !0, keygen: !0, link: !0, meta: !0, param: !0, source: !0, track: !0, wbr: !0 });
  function cn(e, t) {
    if (t) {
      if (Hn[e] && (t.children != null || t.dangerouslySetInnerHTML != null)) throw Error(u(137, e));
      if (t.dangerouslySetInnerHTML != null) {
        if (t.children != null) throw Error(u(60));
        if (typeof t.dangerouslySetInnerHTML != "object" || !("__html" in t.dangerouslySetInnerHTML)) throw Error(u(61));
      }
      if (t.style != null && typeof t.style != "object") throw Error(u(62));
    }
  }
  function dn(e, t) {
    if (e.indexOf("-") === -1) return typeof t.is == "string";
    switch (e) {
      case "annotation-xml":
      case "color-profile":
      case "font-face":
      case "font-face-src":
      case "font-face-uri":
      case "font-face-format":
      case "font-face-name":
      case "missing-glyph":
        return !1;
      default:
        return !0;
    }
  }
  var Jt = null;
  function Bt(e) {
    return e = e.target || e.srcElement || window, e.correspondingUseElement && (e = e.correspondingUseElement), e.nodeType === 3 ? e.parentNode : e;
  }
  var Vn = null, yt = null, Wt = null;
  function ir(e) {
    if (e = ll(e)) {
      if (typeof Vn != "function") throw Error(u(280));
      var t = e.stateNode;
      t && (t = Vl(t), Vn(e.stateNode, e.type, t));
    }
  }
  function Ir(e) {
    yt ? Wt ? Wt.push(e) : Wt = [e] : yt = e;
  }
  function kl() {
    if (yt) {
      var e = yt, t = Wt;
      if (Wt = yt = null, ir(e), t) for (e = 0; e < t.length; e++) ir(t[e]);
    }
  }
  function Sl(e, t) {
    return e(t);
  }
  function A() {
  }
  var ye = !1;
  function de(e, t, n) {
    if (ye) return e(t, n);
    ye = !0;
    try {
      return Sl(e, t, n);
    } finally {
      ye = !1, (yt !== null || Wt !== null) && (A(), kl());
    }
  }
  function Ue(e, t) {
    var n = e.stateNode;
    if (n === null) return null;
    var r = Vl(n);
    if (r === null) return null;
    n = r[t];
    e: switch (t) {
      case "onClick":
      case "onClickCapture":
      case "onDoubleClick":
      case "onDoubleClickCapture":
      case "onMouseDown":
      case "onMouseDownCapture":
      case "onMouseMove":
      case "onMouseMoveCapture":
      case "onMouseUp":
      case "onMouseUpCapture":
      case "onMouseEnter":
        (r = !r.disabled) || (e = e.type, r = !(e === "button" || e === "input" || e === "select" || e === "textarea")), e = !r;
        break e;
      default:
        e = !1;
    }
    if (e) return null;
    if (n && typeof n != "function") throw Error(u(231, t, typeof n));
    return n;
  }
  var Ae = !1;
  if (H) try {
    var it = {};
    Object.defineProperty(it, "passive", { get: function() {
      Ae = !0;
    } }), window.addEventListener("test", it, it), window.removeEventListener("test", it, it);
  } catch {
    Ae = !1;
  }
  function Ct(e, t, n, r, l, i, o, d, p) {
    var w = Array.prototype.slice.call(arguments, 3);
    try {
      t.apply(n, w);
    } catch (C) {
      this.onError(C);
    }
  }
  var ft = !1, Se = null, Je = !1, bt = null, Sn = { onError: function(e) {
    ft = !0, Se = e;
  } };
  function jn(e, t, n, r, l, i, o, d, p) {
    ft = !1, Se = null, Ct.apply(Sn, arguments);
  }
  function sr(e, t, n, r, l, i, o, d, p) {
    if (jn.apply(this, arguments), ft) {
      if (ft) {
        var w = Se;
        ft = !1, Se = null;
      } else throw Error(u(198));
      Je || (Je = !0, bt = w);
    }
  }
  function gt(e) {
    var t = e, n = e;
    if (e.alternate) for (; t.return; ) t = t.return;
    else {
      e = t;
      do
        t = e, (t.flags & 4098) !== 0 && (n = t.return), e = t.return;
      while (e);
    }
    return t.tag === 3 ? n : null;
  }
  function or(e) {
    if (e.tag === 13) {
      var t = e.memoizedState;
      if (t === null && (e = e.alternate, e !== null && (t = e.memoizedState)), t !== null) return t.dehydrated;
    }
    return null;
  }
  function ar(e) {
    if (gt(e) !== e) throw Error(u(188));
  }
  function jl(e) {
    var t = e.alternate;
    if (!t) {
      if (t = gt(e), t === null) throw Error(u(188));
      return t !== e ? null : e;
    }
    for (var n = e, r = t; ; ) {
      var l = n.return;
      if (l === null) break;
      var i = l.alternate;
      if (i === null) {
        if (r = l.return, r !== null) {
          n = r;
          continue;
        }
        break;
      }
      if (l.child === i.child) {
        for (i = l.child; i; ) {
          if (i === n) return ar(l), e;
          if (i === r) return ar(l), t;
          i = i.sibling;
        }
        throw Error(u(188));
      }
      if (n.return !== r.return) n = l, r = i;
      else {
        for (var o = !1, d = l.child; d; ) {
          if (d === n) {
            o = !0, n = l, r = i;
            break;
          }
          if (d === r) {
            o = !0, r = l, n = i;
            break;
          }
          d = d.sibling;
        }
        if (!o) {
          for (d = i.child; d; ) {
            if (d === n) {
              o = !0, n = i, r = l;
              break;
            }
            if (d === r) {
              o = !0, r = i, n = l;
              break;
            }
            d = d.sibling;
          }
          if (!o) throw Error(u(189));
        }
      }
      if (n.alternate !== r) throw Error(u(190));
    }
    if (n.tag !== 3) throw Error(u(188));
    return n.stateNode.current === n ? e : t;
  }
  function Dr(e) {
    return e = jl(e), e !== null ? Fr(e) : null;
  }
  function Fr(e) {
    if (e.tag === 5 || e.tag === 6) return e;
    for (e = e.child; e !== null; ) {
      var t = Fr(e);
      if (t !== null) return t;
      e = e.sibling;
    }
    return null;
  }
  var $r = f.unstable_scheduleCallback, Le = f.unstable_cancelCallback, wt = f.unstable_shouldYield, fn = f.unstable_requestPaint, Qe = f.unstable_now, Ac = f.unstable_getCurrentPriorityLevel, Ii = f.unstable_ImmediatePriority, To = f.unstable_UserBlockingPriority, Nl = f.unstable_NormalPriority, Oc = f.unstable_LowPriority, zo = f.unstable_IdlePriority, El = null, en = null;
  function Ic(e) {
    if (en && typeof en.onCommitFiberRoot == "function") try {
      en.onCommitFiberRoot(El, e, void 0, (e.current.flags & 128) === 128);
    } catch {
    }
  }
  var Ht = Math.clz32 ? Math.clz32 : $c, Dc = Math.log, Fc = Math.LN2;
  function $c(e) {
    return e >>>= 0, e === 0 ? 32 : 31 - (Dc(e) / Fc | 0) | 0;
  }
  var _l = 64, Cl = 4194304;
  function Ur(e) {
    switch (e & -e) {
      case 1:
        return 1;
      case 2:
        return 2;
      case 4:
        return 4;
      case 8:
        return 8;
      case 16:
        return 16;
      case 32:
        return 32;
      case 64:
      case 128:
      case 256:
      case 512:
      case 1024:
      case 2048:
      case 4096:
      case 8192:
      case 16384:
      case 32768:
      case 65536:
      case 131072:
      case 262144:
      case 524288:
      case 1048576:
      case 2097152:
        return e & 4194240;
      case 4194304:
      case 8388608:
      case 16777216:
      case 33554432:
      case 67108864:
        return e & 130023424;
      case 134217728:
        return 134217728;
      case 268435456:
        return 268435456;
      case 536870912:
        return 536870912;
      case 1073741824:
        return 1073741824;
      default:
        return e;
    }
  }
  function Rl(e, t) {
    var n = e.pendingLanes;
    if (n === 0) return 0;
    var r = 0, l = e.suspendedLanes, i = e.pingedLanes, o = n & 268435455;
    if (o !== 0) {
      var d = o & ~l;
      d !== 0 ? r = Ur(d) : (i &= o, i !== 0 && (r = Ur(i)));
    } else o = n & ~l, o !== 0 ? r = Ur(o) : i !== 0 && (r = Ur(i));
    if (r === 0) return 0;
    if (t !== 0 && t !== r && (t & l) === 0 && (l = r & -r, i = t & -t, l >= i || l === 16 && (i & 4194240) !== 0)) return t;
    if ((r & 4) !== 0 && (r |= n & 16), t = e.entangledLanes, t !== 0) for (e = e.entanglements, t &= r; 0 < t; ) n = 31 - Ht(t), l = 1 << n, r |= e[n], t &= ~l;
    return r;
  }
  function Uc(e, t) {
    switch (e) {
      case 1:
      case 2:
      case 4:
        return t + 250;
      case 8:
      case 16:
      case 32:
      case 64:
      case 128:
      case 256:
      case 512:
      case 1024:
      case 2048:
      case 4096:
      case 8192:
      case 16384:
      case 32768:
      case 65536:
      case 131072:
      case 262144:
      case 524288:
      case 1048576:
      case 2097152:
        return t + 5e3;
      case 4194304:
      case 8388608:
      case 16777216:
      case 33554432:
      case 67108864:
        return -1;
      case 134217728:
      case 268435456:
      case 536870912:
      case 1073741824:
        return -1;
      default:
        return -1;
    }
  }
  function Bc(e, t) {
    for (var n = e.suspendedLanes, r = e.pingedLanes, l = e.expirationTimes, i = e.pendingLanes; 0 < i; ) {
      var o = 31 - Ht(i), d = 1 << o, p = l[o];
      p === -1 ? ((d & n) === 0 || (d & r) !== 0) && (l[o] = Uc(d, t)) : p <= t && (e.expiredLanes |= d), i &= ~d;
    }
  }
  function Di(e) {
    return e = e.pendingLanes & -1073741825, e !== 0 ? e : e & 1073741824 ? 1073741824 : 0;
  }
  function Ao() {
    var e = _l;
    return _l <<= 1, (_l & 4194240) === 0 && (_l = 64), e;
  }
  function Fi(e) {
    for (var t = [], n = 0; 31 > n; n++) t.push(e);
    return t;
  }
  function Br(e, t, n) {
    e.pendingLanes |= t, t !== 536870912 && (e.suspendedLanes = 0, e.pingedLanes = 0), e = e.eventTimes, t = 31 - Ht(t), e[t] = n;
  }
  function Wc(e, t) {
    var n = e.pendingLanes & ~t;
    e.pendingLanes = t, e.suspendedLanes = 0, e.pingedLanes = 0, e.expiredLanes &= t, e.mutableReadLanes &= t, e.entangledLanes &= t, t = e.entanglements;
    var r = e.eventTimes;
    for (e = e.expirationTimes; 0 < n; ) {
      var l = 31 - Ht(n), i = 1 << l;
      t[l] = 0, r[l] = -1, e[l] = -1, n &= ~i;
    }
  }
  function $i(e, t) {
    var n = e.entangledLanes |= t;
    for (e = e.entanglements; n; ) {
      var r = 31 - Ht(n), l = 1 << r;
      l & t | e[r] & t && (e[r] |= t), n &= ~l;
    }
  }
  var Te = 0;
  function Oo(e) {
    return e &= -e, 1 < e ? 4 < e ? (e & 268435455) !== 0 ? 16 : 536870912 : 4 : 1;
  }
  var Io, Ui, Do, Fo, $o, Bi = !1, Ml = [], Nn = null, En = null, _n = null, Wr = /* @__PURE__ */ new Map(), Hr = /* @__PURE__ */ new Map(), Cn = [], Hc = "mousedown mouseup touchcancel touchend touchstart auxclick dblclick pointercancel pointerdown pointerup dragend dragstart drop compositionend compositionstart keydown keypress keyup input textInput copy cut paste click change contextmenu reset submit".split(" ");
  function Uo(e, t) {
    switch (e) {
      case "focusin":
      case "focusout":
        Nn = null;
        break;
      case "dragenter":
      case "dragleave":
        En = null;
        break;
      case "mouseover":
      case "mouseout":
        _n = null;
        break;
      case "pointerover":
      case "pointerout":
        Wr.delete(t.pointerId);
        break;
      case "gotpointercapture":
      case "lostpointercapture":
        Hr.delete(t.pointerId);
    }
  }
  function Vr(e, t, n, r, l, i) {
    return e === null || e.nativeEvent !== i ? (e = { blockedOn: t, domEventName: n, eventSystemFlags: r, nativeEvent: i, targetContainers: [l] }, t !== null && (t = ll(t), t !== null && Ui(t)), e) : (e.eventSystemFlags |= r, t = e.targetContainers, l !== null && t.indexOf(l) === -1 && t.push(l), e);
  }
  function Vc(e, t, n, r, l) {
    switch (t) {
      case "focusin":
        return Nn = Vr(Nn, e, t, n, r, l), !0;
      case "dragenter":
        return En = Vr(En, e, t, n, r, l), !0;
      case "mouseover":
        return _n = Vr(_n, e, t, n, r, l), !0;
      case "pointerover":
        var i = l.pointerId;
        return Wr.set(i, Vr(Wr.get(i) || null, e, t, n, r, l)), !0;
      case "gotpointercapture":
        return i = l.pointerId, Hr.set(i, Vr(Hr.get(i) || null, e, t, n, r, l)), !0;
    }
    return !1;
  }
  function Bo(e) {
    var t = Qn(e.target);
    if (t !== null) {
      var n = gt(t);
      if (n !== null) {
        if (t = n.tag, t === 13) {
          if (t = or(n), t !== null) {
            e.blockedOn = t, $o(e.priority, function() {
              Do(n);
            });
            return;
          }
        } else if (t === 3 && n.stateNode.current.memoizedState.isDehydrated) {
          e.blockedOn = n.tag === 3 ? n.stateNode.containerInfo : null;
          return;
        }
      }
    }
    e.blockedOn = null;
  }
  function Pl(e) {
    if (e.blockedOn !== null) return !1;
    for (var t = e.targetContainers; 0 < t.length; ) {
      var n = Hi(e.domEventName, e.eventSystemFlags, t[0], e.nativeEvent);
      if (n === null) {
        n = e.nativeEvent;
        var r = new n.constructor(n.type, n);
        Jt = r, n.target.dispatchEvent(r), Jt = null;
      } else return t = ll(n), t !== null && Ui(t), e.blockedOn = n, !1;
      t.shift();
    }
    return !0;
  }
  function Wo(e, t, n) {
    Pl(e) && n.delete(t);
  }
  function Qc() {
    Bi = !1, Nn !== null && Pl(Nn) && (Nn = null), En !== null && Pl(En) && (En = null), _n !== null && Pl(_n) && (_n = null), Wr.forEach(Wo), Hr.forEach(Wo);
  }
  function Qr(e, t) {
    e.blockedOn === t && (e.blockedOn = null, Bi || (Bi = !0, f.unstable_scheduleCallback(f.unstable_NormalPriority, Qc)));
  }
  function Kr(e) {
    function t(l) {
      return Qr(l, e);
    }
    if (0 < Ml.length) {
      Qr(Ml[0], e);
      for (var n = 1; n < Ml.length; n++) {
        var r = Ml[n];
        r.blockedOn === e && (r.blockedOn = null);
      }
    }
    for (Nn !== null && Qr(Nn, e), En !== null && Qr(En, e), _n !== null && Qr(_n, e), Wr.forEach(t), Hr.forEach(t), n = 0; n < Cn.length; n++) r = Cn[n], r.blockedOn === e && (r.blockedOn = null);
    for (; 0 < Cn.length && (n = Cn[0], n.blockedOn === null); ) Bo(n), n.blockedOn === null && Cn.shift();
  }
  var ur = ee.ReactCurrentBatchConfig, Ll = !0;
  function Kc(e, t, n, r) {
    var l = Te, i = ur.transition;
    ur.transition = null;
    try {
      Te = 1, Wi(e, t, n, r);
    } finally {
      Te = l, ur.transition = i;
    }
  }
  function Yc(e, t, n, r) {
    var l = Te, i = ur.transition;
    ur.transition = null;
    try {
      Te = 4, Wi(e, t, n, r);
    } finally {
      Te = l, ur.transition = i;
    }
  }
  function Wi(e, t, n, r) {
    if (Ll) {
      var l = Hi(e, t, n, r);
      if (l === null) ss(e, t, r, Tl, n), Uo(e, r);
      else if (Vc(l, e, t, n, r)) r.stopPropagation();
      else if (Uo(e, r), t & 4 && -1 < Hc.indexOf(e)) {
        for (; l !== null; ) {
          var i = ll(l);
          if (i !== null && Io(i), i = Hi(e, t, n, r), i === null && ss(e, t, r, Tl, n), i === l) break;
          l = i;
        }
        l !== null && r.stopPropagation();
      } else ss(e, t, r, null, n);
    }
  }
  var Tl = null;
  function Hi(e, t, n, r) {
    if (Tl = null, e = Bt(r), e = Qn(e), e !== null) if (t = gt(e), t === null) e = null;
    else if (n = t.tag, n === 13) {
      if (e = or(t), e !== null) return e;
      e = null;
    } else if (n === 3) {
      if (t.stateNode.current.memoizedState.isDehydrated) return t.tag === 3 ? t.stateNode.containerInfo : null;
      e = null;
    } else t !== e && (e = null);
    return Tl = e, null;
  }
  function Ho(e) {
    switch (e) {
      case "cancel":
      case "click":
      case "close":
      case "contextmenu":
      case "copy":
      case "cut":
      case "auxclick":
      case "dblclick":
      case "dragend":
      case "dragstart":
      case "drop":
      case "focusin":
      case "focusout":
      case "input":
      case "invalid":
      case "keydown":
      case "keypress":
      case "keyup":
      case "mousedown":
      case "mouseup":
      case "paste":
      case "pause":
      case "play":
      case "pointercancel":
      case "pointerdown":
      case "pointerup":
      case "ratechange":
      case "reset":
      case "resize":
      case "seeked":
      case "submit":
      case "touchcancel":
      case "touchend":
      case "touchstart":
      case "volumechange":
      case "change":
      case "selectionchange":
      case "textInput":
      case "compositionstart":
      case "compositionend":
      case "compositionupdate":
      case "beforeblur":
      case "afterblur":
      case "beforeinput":
      case "blur":
      case "fullscreenchange":
      case "focus":
      case "hashchange":
      case "popstate":
      case "select":
      case "selectstart":
        return 1;
      case "drag":
      case "dragenter":
      case "dragexit":
      case "dragleave":
      case "dragover":
      case "mousemove":
      case "mouseout":
      case "mouseover":
      case "pointermove":
      case "pointerout":
      case "pointerover":
      case "scroll":
      case "toggle":
      case "touchmove":
      case "wheel":
      case "mouseenter":
      case "mouseleave":
      case "pointerenter":
      case "pointerleave":
        return 4;
      case "message":
        switch (Ac()) {
          case Ii:
            return 1;
          case To:
            return 4;
          case Nl:
          case Oc:
            return 16;
          case zo:
            return 536870912;
          default:
            return 16;
        }
      default:
        return 16;
    }
  }
  var Rn = null, Vi = null, zl = null;
  function Vo() {
    if (zl) return zl;
    var e, t = Vi, n = t.length, r, l = "value" in Rn ? Rn.value : Rn.textContent, i = l.length;
    for (e = 0; e < n && t[e] === l[e]; e++) ;
    var o = n - e;
    for (r = 1; r <= o && t[n - r] === l[i - r]; r++) ;
    return zl = l.slice(e, 1 < r ? 1 - r : void 0);
  }
  function Al(e) {
    var t = e.keyCode;
    return "charCode" in e ? (e = e.charCode, e === 0 && t === 13 && (e = 13)) : e = t, e === 10 && (e = 13), 32 <= e || e === 13 ? e : 0;
  }
  function Ol() {
    return !0;
  }
  function Qo() {
    return !1;
  }
  function Rt(e) {
    function t(n, r, l, i, o) {
      this._reactName = n, this._targetInst = l, this.type = r, this.nativeEvent = i, this.target = o, this.currentTarget = null;
      for (var d in e) e.hasOwnProperty(d) && (n = e[d], this[d] = n ? n(i) : i[d]);
      return this.isDefaultPrevented = (i.defaultPrevented != null ? i.defaultPrevented : i.returnValue === !1) ? Ol : Qo, this.isPropagationStopped = Qo, this;
    }
    return z(t.prototype, { preventDefault: function() {
      this.defaultPrevented = !0;
      var n = this.nativeEvent;
      n && (n.preventDefault ? n.preventDefault() : typeof n.returnValue != "unknown" && (n.returnValue = !1), this.isDefaultPrevented = Ol);
    }, stopPropagation: function() {
      var n = this.nativeEvent;
      n && (n.stopPropagation ? n.stopPropagation() : typeof n.cancelBubble != "unknown" && (n.cancelBubble = !0), this.isPropagationStopped = Ol);
    }, persist: function() {
    }, isPersistent: Ol }), t;
  }
  var cr = { eventPhase: 0, bubbles: 0, cancelable: 0, timeStamp: function(e) {
    return e.timeStamp || Date.now();
  }, defaultPrevented: 0, isTrusted: 0 }, Qi = Rt(cr), Yr = z({}, cr, { view: 0, detail: 0 }), Xc = Rt(Yr), Ki, Yi, Xr, Il = z({}, Yr, { screenX: 0, screenY: 0, clientX: 0, clientY: 0, pageX: 0, pageY: 0, ctrlKey: 0, shiftKey: 0, altKey: 0, metaKey: 0, getModifierState: Gi, button: 0, buttons: 0, relatedTarget: function(e) {
    return e.relatedTarget === void 0 ? e.fromElement === e.srcElement ? e.toElement : e.fromElement : e.relatedTarget;
  }, movementX: function(e) {
    return "movementX" in e ? e.movementX : (e !== Xr && (Xr && e.type === "mousemove" ? (Ki = e.screenX - Xr.screenX, Yi = e.screenY - Xr.screenY) : Yi = Ki = 0, Xr = e), Ki);
  }, movementY: function(e) {
    return "movementY" in e ? e.movementY : Yi;
  } }), Ko = Rt(Il), Gc = z({}, Il, { dataTransfer: 0 }), Zc = Rt(Gc), qc = z({}, Yr, { relatedTarget: 0 }), Xi = Rt(qc), Jc = z({}, cr, { animationName: 0, elapsedTime: 0, pseudoElement: 0 }), bc = Rt(Jc), ed = z({}, cr, { clipboardData: function(e) {
    return "clipboardData" in e ? e.clipboardData : window.clipboardData;
  } }), td = Rt(ed), nd = z({}, cr, { data: 0 }), Yo = Rt(nd), rd = {
    Esc: "Escape",
    Spacebar: " ",
    Left: "ArrowLeft",
    Up: "ArrowUp",
    Right: "ArrowRight",
    Down: "ArrowDown",
    Del: "Delete",
    Win: "OS",
    Menu: "ContextMenu",
    Apps: "ContextMenu",
    Scroll: "ScrollLock",
    MozPrintableKey: "Unidentified"
  }, ld = {
    8: "Backspace",
    9: "Tab",
    12: "Clear",
    13: "Enter",
    16: "Shift",
    17: "Control",
    18: "Alt",
    19: "Pause",
    20: "CapsLock",
    27: "Escape",
    32: " ",
    33: "PageUp",
    34: "PageDown",
    35: "End",
    36: "Home",
    37: "ArrowLeft",
    38: "ArrowUp",
    39: "ArrowRight",
    40: "ArrowDown",
    45: "Insert",
    46: "Delete",
    112: "F1",
    113: "F2",
    114: "F3",
    115: "F4",
    116: "F5",
    117: "F6",
    118: "F7",
    119: "F8",
    120: "F9",
    121: "F10",
    122: "F11",
    123: "F12",
    144: "NumLock",
    145: "ScrollLock",
    224: "Meta"
  }, id = { Alt: "altKey", Control: "ctrlKey", Meta: "metaKey", Shift: "shiftKey" };
  function sd(e) {
    var t = this.nativeEvent;
    return t.getModifierState ? t.getModifierState(e) : (e = id[e]) ? !!t[e] : !1;
  }
  function Gi() {
    return sd;
  }
  var od = z({}, Yr, { key: function(e) {
    if (e.key) {
      var t = rd[e.key] || e.key;
      if (t !== "Unidentified") return t;
    }
    return e.type === "keypress" ? (e = Al(e), e === 13 ? "Enter" : String.fromCharCode(e)) : e.type === "keydown" || e.type === "keyup" ? ld[e.keyCode] || "Unidentified" : "";
  }, code: 0, location: 0, ctrlKey: 0, shiftKey: 0, altKey: 0, metaKey: 0, repeat: 0, locale: 0, getModifierState: Gi, charCode: function(e) {
    return e.type === "keypress" ? Al(e) : 0;
  }, keyCode: function(e) {
    return e.type === "keydown" || e.type === "keyup" ? e.keyCode : 0;
  }, which: function(e) {
    return e.type === "keypress" ? Al(e) : e.type === "keydown" || e.type === "keyup" ? e.keyCode : 0;
  } }), ad = Rt(od), ud = z({}, Il, { pointerId: 0, width: 0, height: 0, pressure: 0, tangentialPressure: 0, tiltX: 0, tiltY: 0, twist: 0, pointerType: 0, isPrimary: 0 }), Xo = Rt(ud), cd = z({}, Yr, { touches: 0, targetTouches: 0, changedTouches: 0, altKey: 0, metaKey: 0, ctrlKey: 0, shiftKey: 0, getModifierState: Gi }), dd = Rt(cd), fd = z({}, cr, { propertyName: 0, elapsedTime: 0, pseudoElement: 0 }), pd = Rt(fd), hd = z({}, Il, {
    deltaX: function(e) {
      return "deltaX" in e ? e.deltaX : "wheelDeltaX" in e ? -e.wheelDeltaX : 0;
    },
    deltaY: function(e) {
      return "deltaY" in e ? e.deltaY : "wheelDeltaY" in e ? -e.wheelDeltaY : "wheelDelta" in e ? -e.wheelDelta : 0;
    },
    deltaZ: 0,
    deltaMode: 0
  }), md = Rt(hd), vd = [9, 13, 27, 32], Zi = H && "CompositionEvent" in window, Gr = null;
  H && "documentMode" in document && (Gr = document.documentMode);
  var yd = H && "TextEvent" in window && !Gr, Go = H && (!Zi || Gr && 8 < Gr && 11 >= Gr), Zo = " ", qo = !1;
  function Jo(e, t) {
    switch (e) {
      case "keyup":
        return vd.indexOf(t.keyCode) !== -1;
      case "keydown":
        return t.keyCode !== 229;
      case "keypress":
      case "mousedown":
      case "focusout":
        return !0;
      default:
        return !1;
    }
  }
  function bo(e) {
    return e = e.detail, typeof e == "object" && "data" in e ? e.data : null;
  }
  var dr = !1;
  function gd(e, t) {
    switch (e) {
      case "compositionend":
        return bo(t);
      case "keypress":
        return t.which !== 32 ? null : (qo = !0, Zo);
      case "textInput":
        return e = t.data, e === Zo && qo ? null : e;
      default:
        return null;
    }
  }
  function wd(e, t) {
    if (dr) return e === "compositionend" || !Zi && Jo(e, t) ? (e = Vo(), zl = Vi = Rn = null, dr = !1, e) : null;
    switch (e) {
      case "paste":
        return null;
      case "keypress":
        if (!(t.ctrlKey || t.altKey || t.metaKey) || t.ctrlKey && t.altKey) {
          if (t.char && 1 < t.char.length) return t.char;
          if (t.which) return String.fromCharCode(t.which);
        }
        return null;
      case "compositionend":
        return Go && t.locale !== "ko" ? null : t.data;
      default:
        return null;
    }
  }
  var xd = { color: !0, date: !0, datetime: !0, "datetime-local": !0, email: !0, month: !0, number: !0, password: !0, range: !0, search: !0, tel: !0, text: !0, time: !0, url: !0, week: !0 };
  function ea(e) {
    var t = e && e.nodeName && e.nodeName.toLowerCase();
    return t === "input" ? !!xd[e.type] : t === "textarea";
  }
  function ta(e, t, n, r) {
    Ir(r), t = Bl(t, "onChange"), 0 < t.length && (n = new Qi("onChange", "change", null, n, r), e.push({ event: n, listeners: t }));
  }
  var Zr = null, qr = null;
  function kd(e) {
    wa(e, 0);
  }
  function Dl(e) {
    var t = vr(e);
    if (xe(t)) return e;
  }
  function Sd(e, t) {
    if (e === "change") return t;
  }
  var na = !1;
  if (H) {
    var qi;
    if (H) {
      var Ji = "oninput" in document;
      if (!Ji) {
        var ra = document.createElement("div");
        ra.setAttribute("oninput", "return;"), Ji = typeof ra.oninput == "function";
      }
      qi = Ji;
    } else qi = !1;
    na = qi && (!document.documentMode || 9 < document.documentMode);
  }
  function la() {
    Zr && (Zr.detachEvent("onpropertychange", ia), qr = Zr = null);
  }
  function ia(e) {
    if (e.propertyName === "value" && Dl(qr)) {
      var t = [];
      ta(t, qr, e, Bt(e)), de(kd, t);
    }
  }
  function jd(e, t, n) {
    e === "focusin" ? (la(), Zr = t, qr = n, Zr.attachEvent("onpropertychange", ia)) : e === "focusout" && la();
  }
  function Nd(e) {
    if (e === "selectionchange" || e === "keyup" || e === "keydown") return Dl(qr);
  }
  function Ed(e, t) {
    if (e === "click") return Dl(t);
  }
  function _d(e, t) {
    if (e === "input" || e === "change") return Dl(t);
  }
  function Cd(e, t) {
    return e === t && (e !== 0 || 1 / e === 1 / t) || e !== e && t !== t;
  }
  var Vt = typeof Object.is == "function" ? Object.is : Cd;
  function Jr(e, t) {
    if (Vt(e, t)) return !0;
    if (typeof e != "object" || e === null || typeof t != "object" || t === null) return !1;
    var n = Object.keys(e), r = Object.keys(t);
    if (n.length !== r.length) return !1;
    for (r = 0; r < n.length; r++) {
      var l = n[r];
      if (!O.call(t, l) || !Vt(e[l], t[l])) return !1;
    }
    return !0;
  }
  function sa(e) {
    for (; e && e.firstChild; ) e = e.firstChild;
    return e;
  }
  function oa(e, t) {
    var n = sa(e);
    e = 0;
    for (var r; n; ) {
      if (n.nodeType === 3) {
        if (r = e + n.textContent.length, e <= t && r >= t) return { node: n, offset: t - e };
        e = r;
      }
      e: {
        for (; n; ) {
          if (n.nextSibling) {
            n = n.nextSibling;
            break e;
          }
          n = n.parentNode;
        }
        n = void 0;
      }
      n = sa(n);
    }
  }
  function aa(e, t) {
    return e && t ? e === t ? !0 : e && e.nodeType === 3 ? !1 : t && t.nodeType === 3 ? aa(e, t.parentNode) : "contains" in e ? e.contains(t) : e.compareDocumentPosition ? !!(e.compareDocumentPosition(t) & 16) : !1 : !1;
  }
  function ua() {
    for (var e = window, t = ze(); t instanceof e.HTMLIFrameElement; ) {
      try {
        var n = typeof t.contentWindow.location.href == "string";
      } catch {
        n = !1;
      }
      if (n) e = t.contentWindow;
      else break;
      t = ze(e.document);
    }
    return t;
  }
  function bi(e) {
    var t = e && e.nodeName && e.nodeName.toLowerCase();
    return t && (t === "input" && (e.type === "text" || e.type === "search" || e.type === "tel" || e.type === "url" || e.type === "password") || t === "textarea" || e.contentEditable === "true");
  }
  function Rd(e) {
    var t = ua(), n = e.focusedElem, r = e.selectionRange;
    if (t !== n && n && n.ownerDocument && aa(n.ownerDocument.documentElement, n)) {
      if (r !== null && bi(n)) {
        if (t = r.start, e = r.end, e === void 0 && (e = t), "selectionStart" in n) n.selectionStart = t, n.selectionEnd = Math.min(e, n.value.length);
        else if (e = (t = n.ownerDocument || document) && t.defaultView || window, e.getSelection) {
          e = e.getSelection();
          var l = n.textContent.length, i = Math.min(r.start, l);
          r = r.end === void 0 ? i : Math.min(r.end, l), !e.extend && i > r && (l = r, r = i, i = l), l = oa(n, i);
          var o = oa(
            n,
            r
          );
          l && o && (e.rangeCount !== 1 || e.anchorNode !== l.node || e.anchorOffset !== l.offset || e.focusNode !== o.node || e.focusOffset !== o.offset) && (t = t.createRange(), t.setStart(l.node, l.offset), e.removeAllRanges(), i > r ? (e.addRange(t), e.extend(o.node, o.offset)) : (t.setEnd(o.node, o.offset), e.addRange(t)));
        }
      }
      for (t = [], e = n; e = e.parentNode; ) e.nodeType === 1 && t.push({ element: e, left: e.scrollLeft, top: e.scrollTop });
      for (typeof n.focus == "function" && n.focus(), n = 0; n < t.length; n++) e = t[n], e.element.scrollLeft = e.left, e.element.scrollTop = e.top;
    }
  }
  var Md = H && "documentMode" in document && 11 >= document.documentMode, fr = null, es = null, br = null, ts = !1;
  function ca(e, t, n) {
    var r = n.window === n ? n.document : n.nodeType === 9 ? n : n.ownerDocument;
    ts || fr == null || fr !== ze(r) || (r = fr, "selectionStart" in r && bi(r) ? r = { start: r.selectionStart, end: r.selectionEnd } : (r = (r.ownerDocument && r.ownerDocument.defaultView || window).getSelection(), r = { anchorNode: r.anchorNode, anchorOffset: r.anchorOffset, focusNode: r.focusNode, focusOffset: r.focusOffset }), br && Jr(br, r) || (br = r, r = Bl(es, "onSelect"), 0 < r.length && (t = new Qi("onSelect", "select", null, t, n), e.push({ event: t, listeners: r }), t.target = fr)));
  }
  function Fl(e, t) {
    var n = {};
    return n[e.toLowerCase()] = t.toLowerCase(), n["Webkit" + e] = "webkit" + t, n["Moz" + e] = "moz" + t, n;
  }
  var pr = { animationend: Fl("Animation", "AnimationEnd"), animationiteration: Fl("Animation", "AnimationIteration"), animationstart: Fl("Animation", "AnimationStart"), transitionend: Fl("Transition", "TransitionEnd") }, ns = {}, da = {};
  H && (da = document.createElement("div").style, "AnimationEvent" in window || (delete pr.animationend.animation, delete pr.animationiteration.animation, delete pr.animationstart.animation), "TransitionEvent" in window || delete pr.transitionend.transition);
  function $l(e) {
    if (ns[e]) return ns[e];
    if (!pr[e]) return e;
    var t = pr[e], n;
    for (n in t) if (t.hasOwnProperty(n) && n in da) return ns[e] = t[n];
    return e;
  }
  var fa = $l("animationend"), pa = $l("animationiteration"), ha = $l("animationstart"), ma = $l("transitionend"), va = /* @__PURE__ */ new Map(), ya = "abort auxClick cancel canPlay canPlayThrough click close contextMenu copy cut drag dragEnd dragEnter dragExit dragLeave dragOver dragStart drop durationChange emptied encrypted ended error gotPointerCapture input invalid keyDown keyPress keyUp load loadedData loadedMetadata loadStart lostPointerCapture mouseDown mouseMove mouseOut mouseOver mouseUp paste pause play playing pointerCancel pointerDown pointerMove pointerOut pointerOver pointerUp progress rateChange reset resize seeked seeking stalled submit suspend timeUpdate touchCancel touchEnd touchStart volumeChange scroll toggle touchMove waiting wheel".split(" ");
  function Mn(e, t) {
    va.set(e, t), S(t, [e]);
  }
  for (var rs = 0; rs < ya.length; rs++) {
    var ls = ya[rs], Pd = ls.toLowerCase(), Ld = ls[0].toUpperCase() + ls.slice(1);
    Mn(Pd, "on" + Ld);
  }
  Mn(fa, "onAnimationEnd"), Mn(pa, "onAnimationIteration"), Mn(ha, "onAnimationStart"), Mn("dblclick", "onDoubleClick"), Mn("focusin", "onFocus"), Mn("focusout", "onBlur"), Mn(ma, "onTransitionEnd"), L("onMouseEnter", ["mouseout", "mouseover"]), L("onMouseLeave", ["mouseout", "mouseover"]), L("onPointerEnter", ["pointerout", "pointerover"]), L("onPointerLeave", ["pointerout", "pointerover"]), S("onChange", "change click focusin focusout input keydown keyup selectionchange".split(" ")), S("onSelect", "focusout contextmenu dragend focusin keydown keyup mousedown mouseup selectionchange".split(" ")), S("onBeforeInput", ["compositionend", "keypress", "textInput", "paste"]), S("onCompositionEnd", "compositionend focusout keydown keypress keyup mousedown".split(" ")), S("onCompositionStart", "compositionstart focusout keydown keypress keyup mousedown".split(" ")), S("onCompositionUpdate", "compositionupdate focusout keydown keypress keyup mousedown".split(" "));
  var el = "abort canplay canplaythrough durationchange emptied encrypted ended error loadeddata loadedmetadata loadstart pause play playing progress ratechange resize seeked seeking stalled suspend timeupdate volumechange waiting".split(" "), Td = new Set("cancel close invalid load scroll toggle".split(" ").concat(el));
  function ga(e, t, n) {
    var r = e.type || "unknown-event";
    e.currentTarget = n, sr(r, t, void 0, e), e.currentTarget = null;
  }
  function wa(e, t) {
    t = (t & 4) !== 0;
    for (var n = 0; n < e.length; n++) {
      var r = e[n], l = r.event;
      r = r.listeners;
      e: {
        var i = void 0;
        if (t) for (var o = r.length - 1; 0 <= o; o--) {
          var d = r[o], p = d.instance, w = d.currentTarget;
          if (d = d.listener, p !== i && l.isPropagationStopped()) break e;
          ga(l, d, w), i = p;
        }
        else for (o = 0; o < r.length; o++) {
          if (d = r[o], p = d.instance, w = d.currentTarget, d = d.listener, p !== i && l.isPropagationStopped()) break e;
          ga(l, d, w), i = p;
        }
      }
    }
    if (Je) throw e = bt, Je = !1, bt = null, e;
  }
  function Fe(e, t) {
    var n = t[fs];
    n === void 0 && (n = t[fs] = /* @__PURE__ */ new Set());
    var r = e + "__bubble";
    n.has(r) || (xa(t, e, 2, !1), n.add(r));
  }
  function is(e, t, n) {
    var r = 0;
    t && (r |= 4), xa(n, e, r, t);
  }
  var Ul = "_reactListening" + Math.random().toString(36).slice(2);
  function tl(e) {
    if (!e[Ul]) {
      e[Ul] = !0, x.forEach(function(n) {
        n !== "selectionchange" && (Td.has(n) || is(n, !1, e), is(n, !0, e));
      });
      var t = e.nodeType === 9 ? e : e.ownerDocument;
      t === null || t[Ul] || (t[Ul] = !0, is("selectionchange", !1, t));
    }
  }
  function xa(e, t, n, r) {
    switch (Ho(t)) {
      case 1:
        var l = Kc;
        break;
      case 4:
        l = Yc;
        break;
      default:
        l = Wi;
    }
    n = l.bind(null, t, n, e), l = void 0, !Ae || t !== "touchstart" && t !== "touchmove" && t !== "wheel" || (l = !0), r ? l !== void 0 ? e.addEventListener(t, n, { capture: !0, passive: l }) : e.addEventListener(t, n, !0) : l !== void 0 ? e.addEventListener(t, n, { passive: l }) : e.addEventListener(t, n, !1);
  }
  function ss(e, t, n, r, l) {
    var i = r;
    if ((t & 1) === 0 && (t & 2) === 0 && r !== null) e: for (; ; ) {
      if (r === null) return;
      var o = r.tag;
      if (o === 3 || o === 4) {
        var d = r.stateNode.containerInfo;
        if (d === l || d.nodeType === 8 && d.parentNode === l) break;
        if (o === 4) for (o = r.return; o !== null; ) {
          var p = o.tag;
          if ((p === 3 || p === 4) && (p = o.stateNode.containerInfo, p === l || p.nodeType === 8 && p.parentNode === l)) return;
          o = o.return;
        }
        for (; d !== null; ) {
          if (o = Qn(d), o === null) return;
          if (p = o.tag, p === 5 || p === 6) {
            r = i = o;
            continue e;
          }
          d = d.parentNode;
        }
      }
      r = r.return;
    }
    de(function() {
      var w = i, C = Bt(n), R = [];
      e: {
        var _ = va.get(e);
        if (_ !== void 0) {
          var F = Qi, B = e;
          switch (e) {
            case "keypress":
              if (Al(n) === 0) break e;
            case "keydown":
            case "keyup":
              F = ad;
              break;
            case "focusin":
              B = "focus", F = Xi;
              break;
            case "focusout":
              B = "blur", F = Xi;
              break;
            case "beforeblur":
            case "afterblur":
              F = Xi;
              break;
            case "click":
              if (n.button === 2) break e;
            case "auxclick":
            case "dblclick":
            case "mousedown":
            case "mousemove":
            case "mouseup":
            case "mouseout":
            case "mouseover":
            case "contextmenu":
              F = Ko;
              break;
            case "drag":
            case "dragend":
            case "dragenter":
            case "dragexit":
            case "dragleave":
            case "dragover":
            case "dragstart":
            case "drop":
              F = Zc;
              break;
            case "touchcancel":
            case "touchend":
            case "touchmove":
            case "touchstart":
              F = dd;
              break;
            case fa:
            case pa:
            case ha:
              F = bc;
              break;
            case ma:
              F = pd;
              break;
            case "scroll":
              F = Xc;
              break;
            case "wheel":
              F = md;
              break;
            case "copy":
            case "cut":
            case "paste":
              F = td;
              break;
            case "gotpointercapture":
            case "lostpointercapture":
            case "pointercancel":
            case "pointerdown":
            case "pointermove":
            case "pointerout":
            case "pointerover":
            case "pointerup":
              F = Xo;
          }
          var W = (t & 4) !== 0, Ke = !W && e === "scroll", v = W ? _ !== null ? _ + "Capture" : null : _;
          W = [];
          for (var m = w, g; m !== null; ) {
            g = m;
            var M = g.stateNode;
            if (g.tag === 5 && M !== null && (g = M, v !== null && (M = Ue(m, v), M != null && W.push(nl(m, M, g)))), Ke) break;
            m = m.return;
          }
          0 < W.length && (_ = new F(_, B, null, n, C), R.push({ event: _, listeners: W }));
        }
      }
      if ((t & 7) === 0) {
        e: {
          if (_ = e === "mouseover" || e === "pointerover", F = e === "mouseout" || e === "pointerout", _ && n !== Jt && (B = n.relatedTarget || n.fromElement) && (Qn(B) || B[pn])) break e;
          if ((F || _) && (_ = C.window === C ? C : (_ = C.ownerDocument) ? _.defaultView || _.parentWindow : window, F ? (B = n.relatedTarget || n.toElement, F = w, B = B ? Qn(B) : null, B !== null && (Ke = gt(B), B !== Ke || B.tag !== 5 && B.tag !== 6) && (B = null)) : (F = null, B = w), F !== B)) {
            if (W = Ko, M = "onMouseLeave", v = "onMouseEnter", m = "mouse", (e === "pointerout" || e === "pointerover") && (W = Xo, M = "onPointerLeave", v = "onPointerEnter", m = "pointer"), Ke = F == null ? _ : vr(F), g = B == null ? _ : vr(B), _ = new W(M, m + "leave", F, n, C), _.target = Ke, _.relatedTarget = g, M = null, Qn(C) === w && (W = new W(v, m + "enter", B, n, C), W.target = g, W.relatedTarget = Ke, M = W), Ke = M, F && B) t: {
              for (W = F, v = B, m = 0, g = W; g; g = hr(g)) m++;
              for (g = 0, M = v; M; M = hr(M)) g++;
              for (; 0 < m - g; ) W = hr(W), m--;
              for (; 0 < g - m; ) v = hr(v), g--;
              for (; m--; ) {
                if (W === v || v !== null && W === v.alternate) break t;
                W = hr(W), v = hr(v);
              }
              W = null;
            }
            else W = null;
            F !== null && ka(R, _, F, W, !1), B !== null && Ke !== null && ka(R, Ke, B, W, !0);
          }
        }
        e: {
          if (_ = w ? vr(w) : window, F = _.nodeName && _.nodeName.toLowerCase(), F === "select" || F === "input" && _.type === "file") var K = Sd;
          else if (ea(_)) if (na) K = _d;
          else {
            K = Nd;
            var le = jd;
          }
          else (F = _.nodeName) && F.toLowerCase() === "input" && (_.type === "checkbox" || _.type === "radio") && (K = Ed);
          if (K && (K = K(e, w))) {
            ta(R, K, n, C);
            break e;
          }
          le && le(e, _, w), e === "focusout" && (le = _._wrapperState) && le.controlled && _.type === "number" && Ie(_, "number", _.value);
        }
        switch (le = w ? vr(w) : window, e) {
          case "focusin":
            (ea(le) || le.contentEditable === "true") && (fr = le, es = w, br = null);
            break;
          case "focusout":
            br = es = fr = null;
            break;
          case "mousedown":
            ts = !0;
            break;
          case "contextmenu":
          case "mouseup":
          case "dragend":
            ts = !1, ca(R, n, C);
            break;
          case "selectionchange":
            if (Md) break;
          case "keydown":
          case "keyup":
            ca(R, n, C);
        }
        var ie;
        if (Zi) e: {
          switch (e) {
            case "compositionstart":
              var ae = "onCompositionStart";
              break e;
            case "compositionend":
              ae = "onCompositionEnd";
              break e;
            case "compositionupdate":
              ae = "onCompositionUpdate";
              break e;
          }
          ae = void 0;
        }
        else dr ? Jo(e, n) && (ae = "onCompositionEnd") : e === "keydown" && n.keyCode === 229 && (ae = "onCompositionStart");
        ae && (Go && n.locale !== "ko" && (dr || ae !== "onCompositionStart" ? ae === "onCompositionEnd" && dr && (ie = Vo()) : (Rn = C, Vi = "value" in Rn ? Rn.value : Rn.textContent, dr = !0)), le = Bl(w, ae), 0 < le.length && (ae = new Yo(ae, e, null, n, C), R.push({ event: ae, listeners: le }), ie ? ae.data = ie : (ie = bo(n), ie !== null && (ae.data = ie)))), (ie = yd ? gd(e, n) : wd(e, n)) && (w = Bl(w, "onBeforeInput"), 0 < w.length && (C = new Yo("onBeforeInput", "beforeinput", null, n, C), R.push({ event: C, listeners: w }), C.data = ie));
      }
      wa(R, t);
    });
  }
  function nl(e, t, n) {
    return { instance: e, listener: t, currentTarget: n };
  }
  function Bl(e, t) {
    for (var n = t + "Capture", r = []; e !== null; ) {
      var l = e, i = l.stateNode;
      l.tag === 5 && i !== null && (l = i, i = Ue(e, n), i != null && r.unshift(nl(e, i, l)), i = Ue(e, t), i != null && r.push(nl(e, i, l))), e = e.return;
    }
    return r;
  }
  function hr(e) {
    if (e === null) return null;
    do
      e = e.return;
    while (e && e.tag !== 5);
    return e || null;
  }
  function ka(e, t, n, r, l) {
    for (var i = t._reactName, o = []; n !== null && n !== r; ) {
      var d = n, p = d.alternate, w = d.stateNode;
      if (p !== null && p === r) break;
      d.tag === 5 && w !== null && (d = w, l ? (p = Ue(n, i), p != null && o.unshift(nl(n, p, d))) : l || (p = Ue(n, i), p != null && o.push(nl(n, p, d)))), n = n.return;
    }
    o.length !== 0 && e.push({ event: t, listeners: o });
  }
  var zd = /\r\n?/g, Ad = /\u0000|\uFFFD/g;
  function Sa(e) {
    return (typeof e == "string" ? e : "" + e).replace(zd, `
`).replace(Ad, "");
  }
  function Wl(e, t, n) {
    if (t = Sa(t), Sa(e) !== t && n) throw Error(u(425));
  }
  function Hl() {
  }
  var os = null, as = null;
  function us(e, t) {
    return e === "textarea" || e === "noscript" || typeof t.children == "string" || typeof t.children == "number" || typeof t.dangerouslySetInnerHTML == "object" && t.dangerouslySetInnerHTML !== null && t.dangerouslySetInnerHTML.__html != null;
  }
  var cs = typeof setTimeout == "function" ? setTimeout : void 0, Od = typeof clearTimeout == "function" ? clearTimeout : void 0, ja = typeof Promise == "function" ? Promise : void 0, Id = typeof queueMicrotask == "function" ? queueMicrotask : typeof ja < "u" ? function(e) {
    return ja.resolve(null).then(e).catch(Dd);
  } : cs;
  function Dd(e) {
    setTimeout(function() {
      throw e;
    });
  }
  function ds(e, t) {
    var n = t, r = 0;
    do {
      var l = n.nextSibling;
      if (e.removeChild(n), l && l.nodeType === 8) if (n = l.data, n === "/$") {
        if (r === 0) {
          e.removeChild(l), Kr(t);
          return;
        }
        r--;
      } else n !== "$" && n !== "$?" && n !== "$!" || r++;
      n = l;
    } while (n);
    Kr(t);
  }
  function Pn(e) {
    for (; e != null; e = e.nextSibling) {
      var t = e.nodeType;
      if (t === 1 || t === 3) break;
      if (t === 8) {
        if (t = e.data, t === "$" || t === "$!" || t === "$?") break;
        if (t === "/$") return null;
      }
    }
    return e;
  }
  function Na(e) {
    e = e.previousSibling;
    for (var t = 0; e; ) {
      if (e.nodeType === 8) {
        var n = e.data;
        if (n === "$" || n === "$!" || n === "$?") {
          if (t === 0) return e;
          t--;
        } else n === "/$" && t++;
      }
      e = e.previousSibling;
    }
    return null;
  }
  var mr = Math.random().toString(36).slice(2), tn = "__reactFiber$" + mr, rl = "__reactProps$" + mr, pn = "__reactContainer$" + mr, fs = "__reactEvents$" + mr, Fd = "__reactListeners$" + mr, $d = "__reactHandles$" + mr;
  function Qn(e) {
    var t = e[tn];
    if (t) return t;
    for (var n = e.parentNode; n; ) {
      if (t = n[pn] || n[tn]) {
        if (n = t.alternate, t.child !== null || n !== null && n.child !== null) for (e = Na(e); e !== null; ) {
          if (n = e[tn]) return n;
          e = Na(e);
        }
        return t;
      }
      e = n, n = e.parentNode;
    }
    return null;
  }
  function ll(e) {
    return e = e[tn] || e[pn], !e || e.tag !== 5 && e.tag !== 6 && e.tag !== 13 && e.tag !== 3 ? null : e;
  }
  function vr(e) {
    if (e.tag === 5 || e.tag === 6) return e.stateNode;
    throw Error(u(33));
  }
  function Vl(e) {
    return e[rl] || null;
  }
  var ps = [], yr = -1;
  function Ln(e) {
    return { current: e };
  }
  function $e(e) {
    0 > yr || (e.current = ps[yr], ps[yr] = null, yr--);
  }
  function De(e, t) {
    yr++, ps[yr] = e.current, e.current = t;
  }
  var Tn = {}, at = Ln(Tn), xt = Ln(!1), Kn = Tn;
  function gr(e, t) {
    var n = e.type.contextTypes;
    if (!n) return Tn;
    var r = e.stateNode;
    if (r && r.__reactInternalMemoizedUnmaskedChildContext === t) return r.__reactInternalMemoizedMaskedChildContext;
    var l = {}, i;
    for (i in n) l[i] = t[i];
    return r && (e = e.stateNode, e.__reactInternalMemoizedUnmaskedChildContext = t, e.__reactInternalMemoizedMaskedChildContext = l), l;
  }
  function kt(e) {
    return e = e.childContextTypes, e != null;
  }
  function Ql() {
    $e(xt), $e(at);
  }
  function Ea(e, t, n) {
    if (at.current !== Tn) throw Error(u(168));
    De(at, t), De(xt, n);
  }
  function _a(e, t, n) {
    var r = e.stateNode;
    if (t = t.childContextTypes, typeof r.getChildContext != "function") return n;
    r = r.getChildContext();
    for (var l in r) if (!(l in t)) throw Error(u(108, X(e) || "Unknown", l));
    return z({}, n, r);
  }
  function Kl(e) {
    return e = (e = e.stateNode) && e.__reactInternalMemoizedMergedChildContext || Tn, Kn = at.current, De(at, e), De(xt, xt.current), !0;
  }
  function Ca(e, t, n) {
    var r = e.stateNode;
    if (!r) throw Error(u(169));
    n ? (e = _a(e, t, Kn), r.__reactInternalMemoizedMergedChildContext = e, $e(xt), $e(at), De(at, e)) : $e(xt), De(xt, n);
  }
  var hn = null, Yl = !1, hs = !1;
  function Ra(e) {
    hn === null ? hn = [e] : hn.push(e);
  }
  function Ud(e) {
    Yl = !0, Ra(e);
  }
  function zn() {
    if (!hs && hn !== null) {
      hs = !0;
      var e = 0, t = Te;
      try {
        var n = hn;
        for (Te = 1; e < n.length; e++) {
          var r = n[e];
          do
            r = r(!0);
          while (r !== null);
        }
        hn = null, Yl = !1;
      } catch (l) {
        throw hn !== null && (hn = hn.slice(e + 1)), $r(Ii, zn), l;
      } finally {
        Te = t, hs = !1;
      }
    }
    return null;
  }
  var wr = [], xr = 0, Xl = null, Gl = 0, Tt = [], zt = 0, Yn = null, mn = 1, vn = "";
  function Xn(e, t) {
    wr[xr++] = Gl, wr[xr++] = Xl, Xl = e, Gl = t;
  }
  function Ma(e, t, n) {
    Tt[zt++] = mn, Tt[zt++] = vn, Tt[zt++] = Yn, Yn = e;
    var r = mn;
    e = vn;
    var l = 32 - Ht(r) - 1;
    r &= ~(1 << l), n += 1;
    var i = 32 - Ht(t) + l;
    if (30 < i) {
      var o = l - l % 5;
      i = (r & (1 << o) - 1).toString(32), r >>= o, l -= o, mn = 1 << 32 - Ht(t) + l | n << l | r, vn = i + e;
    } else mn = 1 << i | n << l | r, vn = e;
  }
  function ms(e) {
    e.return !== null && (Xn(e, 1), Ma(e, 1, 0));
  }
  function vs(e) {
    for (; e === Xl; ) Xl = wr[--xr], wr[xr] = null, Gl = wr[--xr], wr[xr] = null;
    for (; e === Yn; ) Yn = Tt[--zt], Tt[zt] = null, vn = Tt[--zt], Tt[zt] = null, mn = Tt[--zt], Tt[zt] = null;
  }
  var Mt = null, Pt = null, Be = !1, Qt = null;
  function Pa(e, t) {
    var n = Dt(5, null, null, 0);
    n.elementType = "DELETED", n.stateNode = t, n.return = e, t = e.deletions, t === null ? (e.deletions = [n], e.flags |= 16) : t.push(n);
  }
  function La(e, t) {
    switch (e.tag) {
      case 5:
        var n = e.type;
        return t = t.nodeType !== 1 || n.toLowerCase() !== t.nodeName.toLowerCase() ? null : t, t !== null ? (e.stateNode = t, Mt = e, Pt = Pn(t.firstChild), !0) : !1;
      case 6:
        return t = e.pendingProps === "" || t.nodeType !== 3 ? null : t, t !== null ? (e.stateNode = t, Mt = e, Pt = null, !0) : !1;
      case 13:
        return t = t.nodeType !== 8 ? null : t, t !== null ? (n = Yn !== null ? { id: mn, overflow: vn } : null, e.memoizedState = { dehydrated: t, treeContext: n, retryLane: 1073741824 }, n = Dt(18, null, null, 0), n.stateNode = t, n.return = e, e.child = n, Mt = e, Pt = null, !0) : !1;
      default:
        return !1;
    }
  }
  function ys(e) {
    return (e.mode & 1) !== 0 && (e.flags & 128) === 0;
  }
  function gs(e) {
    if (Be) {
      var t = Pt;
      if (t) {
        var n = t;
        if (!La(e, t)) {
          if (ys(e)) throw Error(u(418));
          t = Pn(n.nextSibling);
          var r = Mt;
          t && La(e, t) ? Pa(r, n) : (e.flags = e.flags & -4097 | 2, Be = !1, Mt = e);
        }
      } else {
        if (ys(e)) throw Error(u(418));
        e.flags = e.flags & -4097 | 2, Be = !1, Mt = e;
      }
    }
  }
  function Ta(e) {
    for (e = e.return; e !== null && e.tag !== 5 && e.tag !== 3 && e.tag !== 13; ) e = e.return;
    Mt = e;
  }
  function Zl(e) {
    if (e !== Mt) return !1;
    if (!Be) return Ta(e), Be = !0, !1;
    var t;
    if ((t = e.tag !== 3) && !(t = e.tag !== 5) && (t = e.type, t = t !== "head" && t !== "body" && !us(e.type, e.memoizedProps)), t && (t = Pt)) {
      if (ys(e)) throw za(), Error(u(418));
      for (; t; ) Pa(e, t), t = Pn(t.nextSibling);
    }
    if (Ta(e), e.tag === 13) {
      if (e = e.memoizedState, e = e !== null ? e.dehydrated : null, !e) throw Error(u(317));
      e: {
        for (e = e.nextSibling, t = 0; e; ) {
          if (e.nodeType === 8) {
            var n = e.data;
            if (n === "/$") {
              if (t === 0) {
                Pt = Pn(e.nextSibling);
                break e;
              }
              t--;
            } else n !== "$" && n !== "$!" && n !== "$?" || t++;
          }
          e = e.nextSibling;
        }
        Pt = null;
      }
    } else Pt = Mt ? Pn(e.stateNode.nextSibling) : null;
    return !0;
  }
  function za() {
    for (var e = Pt; e; ) e = Pn(e.nextSibling);
  }
  function kr() {
    Pt = Mt = null, Be = !1;
  }
  function ws(e) {
    Qt === null ? Qt = [e] : Qt.push(e);
  }
  var Bd = ee.ReactCurrentBatchConfig;
  function il(e, t, n) {
    if (e = n.ref, e !== null && typeof e != "function" && typeof e != "object") {
      if (n._owner) {
        if (n = n._owner, n) {
          if (n.tag !== 1) throw Error(u(309));
          var r = n.stateNode;
        }
        if (!r) throw Error(u(147, e));
        var l = r, i = "" + e;
        return t !== null && t.ref !== null && typeof t.ref == "function" && t.ref._stringRef === i ? t.ref : (t = function(o) {
          var d = l.refs;
          o === null ? delete d[i] : d[i] = o;
        }, t._stringRef = i, t);
      }
      if (typeof e != "string") throw Error(u(284));
      if (!n._owner) throw Error(u(290, e));
    }
    return e;
  }
  function ql(e, t) {
    throw e = Object.prototype.toString.call(t), Error(u(31, e === "[object Object]" ? "object with keys {" + Object.keys(t).join(", ") + "}" : e));
  }
  function Aa(e) {
    var t = e._init;
    return t(e._payload);
  }
  function Oa(e) {
    function t(v, m) {
      if (e) {
        var g = v.deletions;
        g === null ? (v.deletions = [m], v.flags |= 16) : g.push(m);
      }
    }
    function n(v, m) {
      if (!e) return null;
      for (; m !== null; ) t(v, m), m = m.sibling;
      return null;
    }
    function r(v, m) {
      for (v = /* @__PURE__ */ new Map(); m !== null; ) m.key !== null ? v.set(m.key, m) : v.set(m.index, m), m = m.sibling;
      return v;
    }
    function l(v, m) {
      return v = Bn(v, m), v.index = 0, v.sibling = null, v;
    }
    function i(v, m, g) {
      return v.index = g, e ? (g = v.alternate, g !== null ? (g = g.index, g < m ? (v.flags |= 2, m) : g) : (v.flags |= 2, m)) : (v.flags |= 1048576, m);
    }
    function o(v) {
      return e && v.alternate === null && (v.flags |= 2), v;
    }
    function d(v, m, g, M) {
      return m === null || m.tag !== 6 ? (m = co(g, v.mode, M), m.return = v, m) : (m = l(m, g), m.return = v, m);
    }
    function p(v, m, g, M) {
      var K = g.type;
      return K === $ ? C(v, m, g.props.children, M, g.key) : m !== null && (m.elementType === K || typeof K == "object" && K !== null && K.$$typeof === _e && Aa(K) === m.type) ? (M = l(m, g.props), M.ref = il(v, m, g), M.return = v, M) : (M = ki(g.type, g.key, g.props, null, v.mode, M), M.ref = il(v, m, g), M.return = v, M);
    }
    function w(v, m, g, M) {
      return m === null || m.tag !== 4 || m.stateNode.containerInfo !== g.containerInfo || m.stateNode.implementation !== g.implementation ? (m = fo(g, v.mode, M), m.return = v, m) : (m = l(m, g.children || []), m.return = v, m);
    }
    function C(v, m, g, M, K) {
      return m === null || m.tag !== 7 ? (m = nr(g, v.mode, M, K), m.return = v, m) : (m = l(m, g), m.return = v, m);
    }
    function R(v, m, g) {
      if (typeof m == "string" && m !== "" || typeof m == "number") return m = co("" + m, v.mode, g), m.return = v, m;
      if (typeof m == "object" && m !== null) {
        switch (m.$$typeof) {
          case V:
            return g = ki(m.type, m.key, m.props, null, v.mode, g), g.ref = il(v, null, m), g.return = v, g;
          case ge:
            return m = fo(m, v.mode, g), m.return = v, m;
          case _e:
            var M = m._init;
            return R(v, M(m._payload), g);
        }
        if (ke(m) || Q(m)) return m = nr(m, v.mode, g, null), m.return = v, m;
        ql(v, m);
      }
      return null;
    }
    function _(v, m, g, M) {
      var K = m !== null ? m.key : null;
      if (typeof g == "string" && g !== "" || typeof g == "number") return K !== null ? null : d(v, m, "" + g, M);
      if (typeof g == "object" && g !== null) {
        switch (g.$$typeof) {
          case V:
            return g.key === K ? p(v, m, g, M) : null;
          case ge:
            return g.key === K ? w(v, m, g, M) : null;
          case _e:
            return K = g._init, _(
              v,
              m,
              K(g._payload),
              M
            );
        }
        if (ke(g) || Q(g)) return K !== null ? null : C(v, m, g, M, null);
        ql(v, g);
      }
      return null;
    }
    function F(v, m, g, M, K) {
      if (typeof M == "string" && M !== "" || typeof M == "number") return v = v.get(g) || null, d(m, v, "" + M, K);
      if (typeof M == "object" && M !== null) {
        switch (M.$$typeof) {
          case V:
            return v = v.get(M.key === null ? g : M.key) || null, p(m, v, M, K);
          case ge:
            return v = v.get(M.key === null ? g : M.key) || null, w(m, v, M, K);
          case _e:
            var le = M._init;
            return F(v, m, g, le(M._payload), K);
        }
        if (ke(M) || Q(M)) return v = v.get(g) || null, C(m, v, M, K, null);
        ql(m, M);
      }
      return null;
    }
    function B(v, m, g, M) {
      for (var K = null, le = null, ie = m, ae = m = 0, tt = null; ie !== null && ae < g.length; ae++) {
        ie.index > ae ? (tt = ie, ie = null) : tt = ie.sibling;
        var Ce = _(v, ie, g[ae], M);
        if (Ce === null) {
          ie === null && (ie = tt);
          break;
        }
        e && ie && Ce.alternate === null && t(v, ie), m = i(Ce, m, ae), le === null ? K = Ce : le.sibling = Ce, le = Ce, ie = tt;
      }
      if (ae === g.length) return n(v, ie), Be && Xn(v, ae), K;
      if (ie === null) {
        for (; ae < g.length; ae++) ie = R(v, g[ae], M), ie !== null && (m = i(ie, m, ae), le === null ? K = ie : le.sibling = ie, le = ie);
        return Be && Xn(v, ae), K;
      }
      for (ie = r(v, ie); ae < g.length; ae++) tt = F(ie, v, ae, g[ae], M), tt !== null && (e && tt.alternate !== null && ie.delete(tt.key === null ? ae : tt.key), m = i(tt, m, ae), le === null ? K = tt : le.sibling = tt, le = tt);
      return e && ie.forEach(function(Wn) {
        return t(v, Wn);
      }), Be && Xn(v, ae), K;
    }
    function W(v, m, g, M) {
      var K = Q(g);
      if (typeof K != "function") throw Error(u(150));
      if (g = K.call(g), g == null) throw Error(u(151));
      for (var le = K = null, ie = m, ae = m = 0, tt = null, Ce = g.next(); ie !== null && !Ce.done; ae++, Ce = g.next()) {
        ie.index > ae ? (tt = ie, ie = null) : tt = ie.sibling;
        var Wn = _(v, ie, Ce.value, M);
        if (Wn === null) {
          ie === null && (ie = tt);
          break;
        }
        e && ie && Wn.alternate === null && t(v, ie), m = i(Wn, m, ae), le === null ? K = Wn : le.sibling = Wn, le = Wn, ie = tt;
      }
      if (Ce.done) return n(
        v,
        ie
      ), Be && Xn(v, ae), K;
      if (ie === null) {
        for (; !Ce.done; ae++, Ce = g.next()) Ce = R(v, Ce.value, M), Ce !== null && (m = i(Ce, m, ae), le === null ? K = Ce : le.sibling = Ce, le = Ce);
        return Be && Xn(v, ae), K;
      }
      for (ie = r(v, ie); !Ce.done; ae++, Ce = g.next()) Ce = F(ie, v, ae, Ce.value, M), Ce !== null && (e && Ce.alternate !== null && ie.delete(Ce.key === null ? ae : Ce.key), m = i(Ce, m, ae), le === null ? K = Ce : le.sibling = Ce, le = Ce);
      return e && ie.forEach(function(kf) {
        return t(v, kf);
      }), Be && Xn(v, ae), K;
    }
    function Ke(v, m, g, M) {
      if (typeof g == "object" && g !== null && g.type === $ && g.key === null && (g = g.props.children), typeof g == "object" && g !== null) {
        switch (g.$$typeof) {
          case V:
            e: {
              for (var K = g.key, le = m; le !== null; ) {
                if (le.key === K) {
                  if (K = g.type, K === $) {
                    if (le.tag === 7) {
                      n(v, le.sibling), m = l(le, g.props.children), m.return = v, v = m;
                      break e;
                    }
                  } else if (le.elementType === K || typeof K == "object" && K !== null && K.$$typeof === _e && Aa(K) === le.type) {
                    n(v, le.sibling), m = l(le, g.props), m.ref = il(v, le, g), m.return = v, v = m;
                    break e;
                  }
                  n(v, le);
                  break;
                } else t(v, le);
                le = le.sibling;
              }
              g.type === $ ? (m = nr(g.props.children, v.mode, M, g.key), m.return = v, v = m) : (M = ki(g.type, g.key, g.props, null, v.mode, M), M.ref = il(v, m, g), M.return = v, v = M);
            }
            return o(v);
          case ge:
            e: {
              for (le = g.key; m !== null; ) {
                if (m.key === le) if (m.tag === 4 && m.stateNode.containerInfo === g.containerInfo && m.stateNode.implementation === g.implementation) {
                  n(v, m.sibling), m = l(m, g.children || []), m.return = v, v = m;
                  break e;
                } else {
                  n(v, m);
                  break;
                }
                else t(v, m);
                m = m.sibling;
              }
              m = fo(g, v.mode, M), m.return = v, v = m;
            }
            return o(v);
          case _e:
            return le = g._init, Ke(v, m, le(g._payload), M);
        }
        if (ke(g)) return B(v, m, g, M);
        if (Q(g)) return W(v, m, g, M);
        ql(v, g);
      }
      return typeof g == "string" && g !== "" || typeof g == "number" ? (g = "" + g, m !== null && m.tag === 6 ? (n(v, m.sibling), m = l(m, g), m.return = v, v = m) : (n(v, m), m = co(g, v.mode, M), m.return = v, v = m), o(v)) : n(v, m);
    }
    return Ke;
  }
  var Sr = Oa(!0), Ia = Oa(!1), Jl = Ln(null), bl = null, jr = null, xs = null;
  function ks() {
    xs = jr = bl = null;
  }
  function Ss(e) {
    var t = Jl.current;
    $e(Jl), e._currentValue = t;
  }
  function js(e, t, n) {
    for (; e !== null; ) {
      var r = e.alternate;
      if ((e.childLanes & t) !== t ? (e.childLanes |= t, r !== null && (r.childLanes |= t)) : r !== null && (r.childLanes & t) !== t && (r.childLanes |= t), e === n) break;
      e = e.return;
    }
  }
  function Nr(e, t) {
    bl = e, xs = jr = null, e = e.dependencies, e !== null && e.firstContext !== null && ((e.lanes & t) !== 0 && (St = !0), e.firstContext = null);
  }
  function At(e) {
    var t = e._currentValue;
    if (xs !== e) if (e = { context: e, memoizedValue: t, next: null }, jr === null) {
      if (bl === null) throw Error(u(308));
      jr = e, bl.dependencies = { lanes: 0, firstContext: e };
    } else jr = jr.next = e;
    return t;
  }
  var Gn = null;
  function Ns(e) {
    Gn === null ? Gn = [e] : Gn.push(e);
  }
  function Da(e, t, n, r) {
    var l = t.interleaved;
    return l === null ? (n.next = n, Ns(t)) : (n.next = l.next, l.next = n), t.interleaved = n, yn(e, r);
  }
  function yn(e, t) {
    e.lanes |= t;
    var n = e.alternate;
    for (n !== null && (n.lanes |= t), n = e, e = e.return; e !== null; ) e.childLanes |= t, n = e.alternate, n !== null && (n.childLanes |= t), n = e, e = e.return;
    return n.tag === 3 ? n.stateNode : null;
  }
  var An = !1;
  function Es(e) {
    e.updateQueue = { baseState: e.memoizedState, firstBaseUpdate: null, lastBaseUpdate: null, shared: { pending: null, interleaved: null, lanes: 0 }, effects: null };
  }
  function Fa(e, t) {
    e = e.updateQueue, t.updateQueue === e && (t.updateQueue = { baseState: e.baseState, firstBaseUpdate: e.firstBaseUpdate, lastBaseUpdate: e.lastBaseUpdate, shared: e.shared, effects: e.effects });
  }
  function gn(e, t) {
    return { eventTime: e, lane: t, tag: 0, payload: null, callback: null, next: null };
  }
  function On(e, t, n) {
    var r = e.updateQueue;
    if (r === null) return null;
    if (r = r.shared, (je & 2) !== 0) {
      var l = r.pending;
      return l === null ? t.next = t : (t.next = l.next, l.next = t), r.pending = t, yn(e, n);
    }
    return l = r.interleaved, l === null ? (t.next = t, Ns(r)) : (t.next = l.next, l.next = t), r.interleaved = t, yn(e, n);
  }
  function ei(e, t, n) {
    if (t = t.updateQueue, t !== null && (t = t.shared, (n & 4194240) !== 0)) {
      var r = t.lanes;
      r &= e.pendingLanes, n |= r, t.lanes = n, $i(e, n);
    }
  }
  function $a(e, t) {
    var n = e.updateQueue, r = e.alternate;
    if (r !== null && (r = r.updateQueue, n === r)) {
      var l = null, i = null;
      if (n = n.firstBaseUpdate, n !== null) {
        do {
          var o = { eventTime: n.eventTime, lane: n.lane, tag: n.tag, payload: n.payload, callback: n.callback, next: null };
          i === null ? l = i = o : i = i.next = o, n = n.next;
        } while (n !== null);
        i === null ? l = i = t : i = i.next = t;
      } else l = i = t;
      n = { baseState: r.baseState, firstBaseUpdate: l, lastBaseUpdate: i, shared: r.shared, effects: r.effects }, e.updateQueue = n;
      return;
    }
    e = n.lastBaseUpdate, e === null ? n.firstBaseUpdate = t : e.next = t, n.lastBaseUpdate = t;
  }
  function ti(e, t, n, r) {
    var l = e.updateQueue;
    An = !1;
    var i = l.firstBaseUpdate, o = l.lastBaseUpdate, d = l.shared.pending;
    if (d !== null) {
      l.shared.pending = null;
      var p = d, w = p.next;
      p.next = null, o === null ? i = w : o.next = w, o = p;
      var C = e.alternate;
      C !== null && (C = C.updateQueue, d = C.lastBaseUpdate, d !== o && (d === null ? C.firstBaseUpdate = w : d.next = w, C.lastBaseUpdate = p));
    }
    if (i !== null) {
      var R = l.baseState;
      o = 0, C = w = p = null, d = i;
      do {
        var _ = d.lane, F = d.eventTime;
        if ((r & _) === _) {
          C !== null && (C = C.next = {
            eventTime: F,
            lane: 0,
            tag: d.tag,
            payload: d.payload,
            callback: d.callback,
            next: null
          });
          e: {
            var B = e, W = d;
            switch (_ = t, F = n, W.tag) {
              case 1:
                if (B = W.payload, typeof B == "function") {
                  R = B.call(F, R, _);
                  break e;
                }
                R = B;
                break e;
              case 3:
                B.flags = B.flags & -65537 | 128;
              case 0:
                if (B = W.payload, _ = typeof B == "function" ? B.call(F, R, _) : B, _ == null) break e;
                R = z({}, R, _);
                break e;
              case 2:
                An = !0;
            }
          }
          d.callback !== null && d.lane !== 0 && (e.flags |= 64, _ = l.effects, _ === null ? l.effects = [d] : _.push(d));
        } else F = { eventTime: F, lane: _, tag: d.tag, payload: d.payload, callback: d.callback, next: null }, C === null ? (w = C = F, p = R) : C = C.next = F, o |= _;
        if (d = d.next, d === null) {
          if (d = l.shared.pending, d === null) break;
          _ = d, d = _.next, _.next = null, l.lastBaseUpdate = _, l.shared.pending = null;
        }
      } while (!0);
      if (C === null && (p = R), l.baseState = p, l.firstBaseUpdate = w, l.lastBaseUpdate = C, t = l.shared.interleaved, t !== null) {
        l = t;
        do
          o |= l.lane, l = l.next;
        while (l !== t);
      } else i === null && (l.shared.lanes = 0);
      Jn |= o, e.lanes = o, e.memoizedState = R;
    }
  }
  function Ua(e, t, n) {
    if (e = t.effects, t.effects = null, e !== null) for (t = 0; t < e.length; t++) {
      var r = e[t], l = r.callback;
      if (l !== null) {
        if (r.callback = null, r = n, typeof l != "function") throw Error(u(191, l));
        l.call(r);
      }
    }
  }
  var sl = {}, nn = Ln(sl), ol = Ln(sl), al = Ln(sl);
  function Zn(e) {
    if (e === sl) throw Error(u(174));
    return e;
  }
  function _s(e, t) {
    switch (De(al, t), De(ol, e), De(nn, sl), e = t.nodeType, e) {
      case 9:
      case 11:
        t = (t = t.documentElement) ? t.namespaceURI : an(null, "");
        break;
      default:
        e = e === 8 ? t.parentNode : t, t = e.namespaceURI || null, e = e.tagName, t = an(t, e);
    }
    $e(nn), De(nn, t);
  }
  function Er() {
    $e(nn), $e(ol), $e(al);
  }
  function Ba(e) {
    Zn(al.current);
    var t = Zn(nn.current), n = an(t, e.type);
    t !== n && (De(ol, e), De(nn, n));
  }
  function Cs(e) {
    ol.current === e && ($e(nn), $e(ol));
  }
  var We = Ln(0);
  function ni(e) {
    for (var t = e; t !== null; ) {
      if (t.tag === 13) {
        var n = t.memoizedState;
        if (n !== null && (n = n.dehydrated, n === null || n.data === "$?" || n.data === "$!")) return t;
      } else if (t.tag === 19 && t.memoizedProps.revealOrder !== void 0) {
        if ((t.flags & 128) !== 0) return t;
      } else if (t.child !== null) {
        t.child.return = t, t = t.child;
        continue;
      }
      if (t === e) break;
      for (; t.sibling === null; ) {
        if (t.return === null || t.return === e) return null;
        t = t.return;
      }
      t.sibling.return = t.return, t = t.sibling;
    }
    return null;
  }
  var Rs = [];
  function Ms() {
    for (var e = 0; e < Rs.length; e++) Rs[e]._workInProgressVersionPrimary = null;
    Rs.length = 0;
  }
  var ri = ee.ReactCurrentDispatcher, Ps = ee.ReactCurrentBatchConfig, qn = 0, He = null, Ze = null, be = null, li = !1, ul = !1, cl = 0, Wd = 0;
  function ut() {
    throw Error(u(321));
  }
  function Ls(e, t) {
    if (t === null) return !1;
    for (var n = 0; n < t.length && n < e.length; n++) if (!Vt(e[n], t[n])) return !1;
    return !0;
  }
  function Ts(e, t, n, r, l, i) {
    if (qn = i, He = t, t.memoizedState = null, t.updateQueue = null, t.lanes = 0, ri.current = e === null || e.memoizedState === null ? Kd : Yd, e = n(r, l), ul) {
      i = 0;
      do {
        if (ul = !1, cl = 0, 25 <= i) throw Error(u(301));
        i += 1, be = Ze = null, t.updateQueue = null, ri.current = Xd, e = n(r, l);
      } while (ul);
    }
    if (ri.current = oi, t = Ze !== null && Ze.next !== null, qn = 0, be = Ze = He = null, li = !1, t) throw Error(u(300));
    return e;
  }
  function zs() {
    var e = cl !== 0;
    return cl = 0, e;
  }
  function rn() {
    var e = { memoizedState: null, baseState: null, baseQueue: null, queue: null, next: null };
    return be === null ? He.memoizedState = be = e : be = be.next = e, be;
  }
  function Ot() {
    if (Ze === null) {
      var e = He.alternate;
      e = e !== null ? e.memoizedState : null;
    } else e = Ze.next;
    var t = be === null ? He.memoizedState : be.next;
    if (t !== null) be = t, Ze = e;
    else {
      if (e === null) throw Error(u(310));
      Ze = e, e = { memoizedState: Ze.memoizedState, baseState: Ze.baseState, baseQueue: Ze.baseQueue, queue: Ze.queue, next: null }, be === null ? He.memoizedState = be = e : be = be.next = e;
    }
    return be;
  }
  function dl(e, t) {
    return typeof t == "function" ? t(e) : t;
  }
  function As(e) {
    var t = Ot(), n = t.queue;
    if (n === null) throw Error(u(311));
    n.lastRenderedReducer = e;
    var r = Ze, l = r.baseQueue, i = n.pending;
    if (i !== null) {
      if (l !== null) {
        var o = l.next;
        l.next = i.next, i.next = o;
      }
      r.baseQueue = l = i, n.pending = null;
    }
    if (l !== null) {
      i = l.next, r = r.baseState;
      var d = o = null, p = null, w = i;
      do {
        var C = w.lane;
        if ((qn & C) === C) p !== null && (p = p.next = { lane: 0, action: w.action, hasEagerState: w.hasEagerState, eagerState: w.eagerState, next: null }), r = w.hasEagerState ? w.eagerState : e(r, w.action);
        else {
          var R = {
            lane: C,
            action: w.action,
            hasEagerState: w.hasEagerState,
            eagerState: w.eagerState,
            next: null
          };
          p === null ? (d = p = R, o = r) : p = p.next = R, He.lanes |= C, Jn |= C;
        }
        w = w.next;
      } while (w !== null && w !== i);
      p === null ? o = r : p.next = d, Vt(r, t.memoizedState) || (St = !0), t.memoizedState = r, t.baseState = o, t.baseQueue = p, n.lastRenderedState = r;
    }
    if (e = n.interleaved, e !== null) {
      l = e;
      do
        i = l.lane, He.lanes |= i, Jn |= i, l = l.next;
      while (l !== e);
    } else l === null && (n.lanes = 0);
    return [t.memoizedState, n.dispatch];
  }
  function Os(e) {
    var t = Ot(), n = t.queue;
    if (n === null) throw Error(u(311));
    n.lastRenderedReducer = e;
    var r = n.dispatch, l = n.pending, i = t.memoizedState;
    if (l !== null) {
      n.pending = null;
      var o = l = l.next;
      do
        i = e(i, o.action), o = o.next;
      while (o !== l);
      Vt(i, t.memoizedState) || (St = !0), t.memoizedState = i, t.baseQueue === null && (t.baseState = i), n.lastRenderedState = i;
    }
    return [i, r];
  }
  function Wa() {
  }
  function Ha(e, t) {
    var n = He, r = Ot(), l = t(), i = !Vt(r.memoizedState, l);
    if (i && (r.memoizedState = l, St = !0), r = r.queue, Is(Ka.bind(null, n, r, e), [e]), r.getSnapshot !== t || i || be !== null && be.memoizedState.tag & 1) {
      if (n.flags |= 2048, fl(9, Qa.bind(null, n, r, l, t), void 0, null), et === null) throw Error(u(349));
      (qn & 30) !== 0 || Va(n, t, l);
    }
    return l;
  }
  function Va(e, t, n) {
    e.flags |= 16384, e = { getSnapshot: t, value: n }, t = He.updateQueue, t === null ? (t = { lastEffect: null, stores: null }, He.updateQueue = t, t.stores = [e]) : (n = t.stores, n === null ? t.stores = [e] : n.push(e));
  }
  function Qa(e, t, n, r) {
    t.value = n, t.getSnapshot = r, Ya(t) && Xa(e);
  }
  function Ka(e, t, n) {
    return n(function() {
      Ya(t) && Xa(e);
    });
  }
  function Ya(e) {
    var t = e.getSnapshot;
    e = e.value;
    try {
      var n = t();
      return !Vt(e, n);
    } catch {
      return !0;
    }
  }
  function Xa(e) {
    var t = yn(e, 1);
    t !== null && Gt(t, e, 1, -1);
  }
  function Ga(e) {
    var t = rn();
    return typeof e == "function" && (e = e()), t.memoizedState = t.baseState = e, e = { pending: null, interleaved: null, lanes: 0, dispatch: null, lastRenderedReducer: dl, lastRenderedState: e }, t.queue = e, e = e.dispatch = Qd.bind(null, He, e), [t.memoizedState, e];
  }
  function fl(e, t, n, r) {
    return e = { tag: e, create: t, destroy: n, deps: r, next: null }, t = He.updateQueue, t === null ? (t = { lastEffect: null, stores: null }, He.updateQueue = t, t.lastEffect = e.next = e) : (n = t.lastEffect, n === null ? t.lastEffect = e.next = e : (r = n.next, n.next = e, e.next = r, t.lastEffect = e)), e;
  }
  function Za() {
    return Ot().memoizedState;
  }
  function ii(e, t, n, r) {
    var l = rn();
    He.flags |= e, l.memoizedState = fl(1 | t, n, void 0, r === void 0 ? null : r);
  }
  function si(e, t, n, r) {
    var l = Ot();
    r = r === void 0 ? null : r;
    var i = void 0;
    if (Ze !== null) {
      var o = Ze.memoizedState;
      if (i = o.destroy, r !== null && Ls(r, o.deps)) {
        l.memoizedState = fl(t, n, i, r);
        return;
      }
    }
    He.flags |= e, l.memoizedState = fl(1 | t, n, i, r);
  }
  function qa(e, t) {
    return ii(8390656, 8, e, t);
  }
  function Is(e, t) {
    return si(2048, 8, e, t);
  }
  function Ja(e, t) {
    return si(4, 2, e, t);
  }
  function ba(e, t) {
    return si(4, 4, e, t);
  }
  function eu(e, t) {
    if (typeof t == "function") return e = e(), t(e), function() {
      t(null);
    };
    if (t != null) return e = e(), t.current = e, function() {
      t.current = null;
    };
  }
  function tu(e, t, n) {
    return n = n != null ? n.concat([e]) : null, si(4, 4, eu.bind(null, t, e), n);
  }
  function Ds() {
  }
  function nu(e, t) {
    var n = Ot();
    t = t === void 0 ? null : t;
    var r = n.memoizedState;
    return r !== null && t !== null && Ls(t, r[1]) ? r[0] : (n.memoizedState = [e, t], e);
  }
  function ru(e, t) {
    var n = Ot();
    t = t === void 0 ? null : t;
    var r = n.memoizedState;
    return r !== null && t !== null && Ls(t, r[1]) ? r[0] : (e = e(), n.memoizedState = [e, t], e);
  }
  function lu(e, t, n) {
    return (qn & 21) === 0 ? (e.baseState && (e.baseState = !1, St = !0), e.memoizedState = n) : (Vt(n, t) || (n = Ao(), He.lanes |= n, Jn |= n, e.baseState = !0), t);
  }
  function Hd(e, t) {
    var n = Te;
    Te = n !== 0 && 4 > n ? n : 4, e(!0);
    var r = Ps.transition;
    Ps.transition = {};
    try {
      e(!1), t();
    } finally {
      Te = n, Ps.transition = r;
    }
  }
  function iu() {
    return Ot().memoizedState;
  }
  function Vd(e, t, n) {
    var r = $n(e);
    if (n = { lane: r, action: n, hasEagerState: !1, eagerState: null, next: null }, su(e)) ou(t, n);
    else if (n = Da(e, t, n, r), n !== null) {
      var l = ht();
      Gt(n, e, r, l), au(n, t, r);
    }
  }
  function Qd(e, t, n) {
    var r = $n(e), l = { lane: r, action: n, hasEagerState: !1, eagerState: null, next: null };
    if (su(e)) ou(t, l);
    else {
      var i = e.alternate;
      if (e.lanes === 0 && (i === null || i.lanes === 0) && (i = t.lastRenderedReducer, i !== null)) try {
        var o = t.lastRenderedState, d = i(o, n);
        if (l.hasEagerState = !0, l.eagerState = d, Vt(d, o)) {
          var p = t.interleaved;
          p === null ? (l.next = l, Ns(t)) : (l.next = p.next, p.next = l), t.interleaved = l;
          return;
        }
      } catch {
      } finally {
      }
      n = Da(e, t, l, r), n !== null && (l = ht(), Gt(n, e, r, l), au(n, t, r));
    }
  }
  function su(e) {
    var t = e.alternate;
    return e === He || t !== null && t === He;
  }
  function ou(e, t) {
    ul = li = !0;
    var n = e.pending;
    n === null ? t.next = t : (t.next = n.next, n.next = t), e.pending = t;
  }
  function au(e, t, n) {
    if ((n & 4194240) !== 0) {
      var r = t.lanes;
      r &= e.pendingLanes, n |= r, t.lanes = n, $i(e, n);
    }
  }
  var oi = { readContext: At, useCallback: ut, useContext: ut, useEffect: ut, useImperativeHandle: ut, useInsertionEffect: ut, useLayoutEffect: ut, useMemo: ut, useReducer: ut, useRef: ut, useState: ut, useDebugValue: ut, useDeferredValue: ut, useTransition: ut, useMutableSource: ut, useSyncExternalStore: ut, useId: ut, unstable_isNewReconciler: !1 }, Kd = { readContext: At, useCallback: function(e, t) {
    return rn().memoizedState = [e, t === void 0 ? null : t], e;
  }, useContext: At, useEffect: qa, useImperativeHandle: function(e, t, n) {
    return n = n != null ? n.concat([e]) : null, ii(
      4194308,
      4,
      eu.bind(null, t, e),
      n
    );
  }, useLayoutEffect: function(e, t) {
    return ii(4194308, 4, e, t);
  }, useInsertionEffect: function(e, t) {
    return ii(4, 2, e, t);
  }, useMemo: function(e, t) {
    var n = rn();
    return t = t === void 0 ? null : t, e = e(), n.memoizedState = [e, t], e;
  }, useReducer: function(e, t, n) {
    var r = rn();
    return t = n !== void 0 ? n(t) : t, r.memoizedState = r.baseState = t, e = { pending: null, interleaved: null, lanes: 0, dispatch: null, lastRenderedReducer: e, lastRenderedState: t }, r.queue = e, e = e.dispatch = Vd.bind(null, He, e), [r.memoizedState, e];
  }, useRef: function(e) {
    var t = rn();
    return e = { current: e }, t.memoizedState = e;
  }, useState: Ga, useDebugValue: Ds, useDeferredValue: function(e) {
    return rn().memoizedState = e;
  }, useTransition: function() {
    var e = Ga(!1), t = e[0];
    return e = Hd.bind(null, e[1]), rn().memoizedState = e, [t, e];
  }, useMutableSource: function() {
  }, useSyncExternalStore: function(e, t, n) {
    var r = He, l = rn();
    if (Be) {
      if (n === void 0) throw Error(u(407));
      n = n();
    } else {
      if (n = t(), et === null) throw Error(u(349));
      (qn & 30) !== 0 || Va(r, t, n);
    }
    l.memoizedState = n;
    var i = { value: n, getSnapshot: t };
    return l.queue = i, qa(Ka.bind(
      null,
      r,
      i,
      e
    ), [e]), r.flags |= 2048, fl(9, Qa.bind(null, r, i, n, t), void 0, null), n;
  }, useId: function() {
    var e = rn(), t = et.identifierPrefix;
    if (Be) {
      var n = vn, r = mn;
      n = (r & ~(1 << 32 - Ht(r) - 1)).toString(32) + n, t = ":" + t + "R" + n, n = cl++, 0 < n && (t += "H" + n.toString(32)), t += ":";
    } else n = Wd++, t = ":" + t + "r" + n.toString(32) + ":";
    return e.memoizedState = t;
  }, unstable_isNewReconciler: !1 }, Yd = {
    readContext: At,
    useCallback: nu,
    useContext: At,
    useEffect: Is,
    useImperativeHandle: tu,
    useInsertionEffect: Ja,
    useLayoutEffect: ba,
    useMemo: ru,
    useReducer: As,
    useRef: Za,
    useState: function() {
      return As(dl);
    },
    useDebugValue: Ds,
    useDeferredValue: function(e) {
      var t = Ot();
      return lu(t, Ze.memoizedState, e);
    },
    useTransition: function() {
      var e = As(dl)[0], t = Ot().memoizedState;
      return [e, t];
    },
    useMutableSource: Wa,
    useSyncExternalStore: Ha,
    useId: iu,
    unstable_isNewReconciler: !1
  }, Xd = { readContext: At, useCallback: nu, useContext: At, useEffect: Is, useImperativeHandle: tu, useInsertionEffect: Ja, useLayoutEffect: ba, useMemo: ru, useReducer: Os, useRef: Za, useState: function() {
    return Os(dl);
  }, useDebugValue: Ds, useDeferredValue: function(e) {
    var t = Ot();
    return Ze === null ? t.memoizedState = e : lu(t, Ze.memoizedState, e);
  }, useTransition: function() {
    var e = Os(dl)[0], t = Ot().memoizedState;
    return [e, t];
  }, useMutableSource: Wa, useSyncExternalStore: Ha, useId: iu, unstable_isNewReconciler: !1 };
  function Kt(e, t) {
    if (e && e.defaultProps) {
      t = z({}, t), e = e.defaultProps;
      for (var n in e) t[n] === void 0 && (t[n] = e[n]);
      return t;
    }
    return t;
  }
  function Fs(e, t, n, r) {
    t = e.memoizedState, n = n(r, t), n = n == null ? t : z({}, t, n), e.memoizedState = n, e.lanes === 0 && (e.updateQueue.baseState = n);
  }
  var ai = { isMounted: function(e) {
    return (e = e._reactInternals) ? gt(e) === e : !1;
  }, enqueueSetState: function(e, t, n) {
    e = e._reactInternals;
    var r = ht(), l = $n(e), i = gn(r, l);
    i.payload = t, n != null && (i.callback = n), t = On(e, i, l), t !== null && (Gt(t, e, l, r), ei(t, e, l));
  }, enqueueReplaceState: function(e, t, n) {
    e = e._reactInternals;
    var r = ht(), l = $n(e), i = gn(r, l);
    i.tag = 1, i.payload = t, n != null && (i.callback = n), t = On(e, i, l), t !== null && (Gt(t, e, l, r), ei(t, e, l));
  }, enqueueForceUpdate: function(e, t) {
    e = e._reactInternals;
    var n = ht(), r = $n(e), l = gn(n, r);
    l.tag = 2, t != null && (l.callback = t), t = On(e, l, r), t !== null && (Gt(t, e, r, n), ei(t, e, r));
  } };
  function uu(e, t, n, r, l, i, o) {
    return e = e.stateNode, typeof e.shouldComponentUpdate == "function" ? e.shouldComponentUpdate(r, i, o) : t.prototype && t.prototype.isPureReactComponent ? !Jr(n, r) || !Jr(l, i) : !0;
  }
  function cu(e, t, n) {
    var r = !1, l = Tn, i = t.contextType;
    return typeof i == "object" && i !== null ? i = At(i) : (l = kt(t) ? Kn : at.current, r = t.contextTypes, i = (r = r != null) ? gr(e, l) : Tn), t = new t(n, i), e.memoizedState = t.state !== null && t.state !== void 0 ? t.state : null, t.updater = ai, e.stateNode = t, t._reactInternals = e, r && (e = e.stateNode, e.__reactInternalMemoizedUnmaskedChildContext = l, e.__reactInternalMemoizedMaskedChildContext = i), t;
  }
  function du(e, t, n, r) {
    e = t.state, typeof t.componentWillReceiveProps == "function" && t.componentWillReceiveProps(n, r), typeof t.UNSAFE_componentWillReceiveProps == "function" && t.UNSAFE_componentWillReceiveProps(n, r), t.state !== e && ai.enqueueReplaceState(t, t.state, null);
  }
  function $s(e, t, n, r) {
    var l = e.stateNode;
    l.props = n, l.state = e.memoizedState, l.refs = {}, Es(e);
    var i = t.contextType;
    typeof i == "object" && i !== null ? l.context = At(i) : (i = kt(t) ? Kn : at.current, l.context = gr(e, i)), l.state = e.memoizedState, i = t.getDerivedStateFromProps, typeof i == "function" && (Fs(e, t, i, n), l.state = e.memoizedState), typeof t.getDerivedStateFromProps == "function" || typeof l.getSnapshotBeforeUpdate == "function" || typeof l.UNSAFE_componentWillMount != "function" && typeof l.componentWillMount != "function" || (t = l.state, typeof l.componentWillMount == "function" && l.componentWillMount(), typeof l.UNSAFE_componentWillMount == "function" && l.UNSAFE_componentWillMount(), t !== l.state && ai.enqueueReplaceState(l, l.state, null), ti(e, n, l, r), l.state = e.memoizedState), typeof l.componentDidMount == "function" && (e.flags |= 4194308);
  }
  function _r(e, t) {
    try {
      var n = "", r = t;
      do
        n += N(r), r = r.return;
      while (r);
      var l = n;
    } catch (i) {
      l = `
Error generating stack: ` + i.message + `
` + i.stack;
    }
    return { value: e, source: t, stack: l, digest: null };
  }
  function Us(e, t, n) {
    return { value: e, source: null, stack: n ?? null, digest: t ?? null };
  }
  function Bs(e, t) {
    try {
      console.error(t.value);
    } catch (n) {
      setTimeout(function() {
        throw n;
      });
    }
  }
  var Gd = typeof WeakMap == "function" ? WeakMap : Map;
  function fu(e, t, n) {
    n = gn(-1, n), n.tag = 3, n.payload = { element: null };
    var r = t.value;
    return n.callback = function() {
      mi || (mi = !0, no = r), Bs(e, t);
    }, n;
  }
  function pu(e, t, n) {
    n = gn(-1, n), n.tag = 3;
    var r = e.type.getDerivedStateFromError;
    if (typeof r == "function") {
      var l = t.value;
      n.payload = function() {
        return r(l);
      }, n.callback = function() {
        Bs(e, t);
      };
    }
    var i = e.stateNode;
    return i !== null && typeof i.componentDidCatch == "function" && (n.callback = function() {
      Bs(e, t), typeof r != "function" && (Dn === null ? Dn = /* @__PURE__ */ new Set([this]) : Dn.add(this));
      var o = t.stack;
      this.componentDidCatch(t.value, { componentStack: o !== null ? o : "" });
    }), n;
  }
  function hu(e, t, n) {
    var r = e.pingCache;
    if (r === null) {
      r = e.pingCache = new Gd();
      var l = /* @__PURE__ */ new Set();
      r.set(t, l);
    } else l = r.get(t), l === void 0 && (l = /* @__PURE__ */ new Set(), r.set(t, l));
    l.has(n) || (l.add(n), e = cf.bind(null, e, t, n), t.then(e, e));
  }
  function mu(e) {
    do {
      var t;
      if ((t = e.tag === 13) && (t = e.memoizedState, t = t !== null ? t.dehydrated !== null : !0), t) return e;
      e = e.return;
    } while (e !== null);
    return null;
  }
  function vu(e, t, n, r, l) {
    return (e.mode & 1) === 0 ? (e === t ? e.flags |= 65536 : (e.flags |= 128, n.flags |= 131072, n.flags &= -52805, n.tag === 1 && (n.alternate === null ? n.tag = 17 : (t = gn(-1, 1), t.tag = 2, On(n, t, 1))), n.lanes |= 1), e) : (e.flags |= 65536, e.lanes = l, e);
  }
  var Zd = ee.ReactCurrentOwner, St = !1;
  function pt(e, t, n, r) {
    t.child = e === null ? Ia(t, null, n, r) : Sr(t, e.child, n, r);
  }
  function yu(e, t, n, r, l) {
    n = n.render;
    var i = t.ref;
    return Nr(t, l), r = Ts(e, t, n, r, i, l), n = zs(), e !== null && !St ? (t.updateQueue = e.updateQueue, t.flags &= -2053, e.lanes &= ~l, wn(e, t, l)) : (Be && n && ms(t), t.flags |= 1, pt(e, t, r, l), t.child);
  }
  function gu(e, t, n, r, l) {
    if (e === null) {
      var i = n.type;
      return typeof i == "function" && !uo(i) && i.defaultProps === void 0 && n.compare === null && n.defaultProps === void 0 ? (t.tag = 15, t.type = i, wu(e, t, i, r, l)) : (e = ki(n.type, null, r, t, t.mode, l), e.ref = t.ref, e.return = t, t.child = e);
    }
    if (i = e.child, (e.lanes & l) === 0) {
      var o = i.memoizedProps;
      if (n = n.compare, n = n !== null ? n : Jr, n(o, r) && e.ref === t.ref) return wn(e, t, l);
    }
    return t.flags |= 1, e = Bn(i, r), e.ref = t.ref, e.return = t, t.child = e;
  }
  function wu(e, t, n, r, l) {
    if (e !== null) {
      var i = e.memoizedProps;
      if (Jr(i, r) && e.ref === t.ref) if (St = !1, t.pendingProps = r = i, (e.lanes & l) !== 0) (e.flags & 131072) !== 0 && (St = !0);
      else return t.lanes = e.lanes, wn(e, t, l);
    }
    return Ws(e, t, n, r, l);
  }
  function xu(e, t, n) {
    var r = t.pendingProps, l = r.children, i = e !== null ? e.memoizedState : null;
    if (r.mode === "hidden") if ((t.mode & 1) === 0) t.memoizedState = { baseLanes: 0, cachePool: null, transitions: null }, De(Rr, Lt), Lt |= n;
    else {
      if ((n & 1073741824) === 0) return e = i !== null ? i.baseLanes | n : n, t.lanes = t.childLanes = 1073741824, t.memoizedState = { baseLanes: e, cachePool: null, transitions: null }, t.updateQueue = null, De(Rr, Lt), Lt |= e, null;
      t.memoizedState = { baseLanes: 0, cachePool: null, transitions: null }, r = i !== null ? i.baseLanes : n, De(Rr, Lt), Lt |= r;
    }
    else i !== null ? (r = i.baseLanes | n, t.memoizedState = null) : r = n, De(Rr, Lt), Lt |= r;
    return pt(e, t, l, n), t.child;
  }
  function ku(e, t) {
    var n = t.ref;
    (e === null && n !== null || e !== null && e.ref !== n) && (t.flags |= 512, t.flags |= 2097152);
  }
  function Ws(e, t, n, r, l) {
    var i = kt(n) ? Kn : at.current;
    return i = gr(t, i), Nr(t, l), n = Ts(e, t, n, r, i, l), r = zs(), e !== null && !St ? (t.updateQueue = e.updateQueue, t.flags &= -2053, e.lanes &= ~l, wn(e, t, l)) : (Be && r && ms(t), t.flags |= 1, pt(e, t, n, l), t.child);
  }
  function Su(e, t, n, r, l) {
    if (kt(n)) {
      var i = !0;
      Kl(t);
    } else i = !1;
    if (Nr(t, l), t.stateNode === null) ci(e, t), cu(t, n, r), $s(t, n, r, l), r = !0;
    else if (e === null) {
      var o = t.stateNode, d = t.memoizedProps;
      o.props = d;
      var p = o.context, w = n.contextType;
      typeof w == "object" && w !== null ? w = At(w) : (w = kt(n) ? Kn : at.current, w = gr(t, w));
      var C = n.getDerivedStateFromProps, R = typeof C == "function" || typeof o.getSnapshotBeforeUpdate == "function";
      R || typeof o.UNSAFE_componentWillReceiveProps != "function" && typeof o.componentWillReceiveProps != "function" || (d !== r || p !== w) && du(t, o, r, w), An = !1;
      var _ = t.memoizedState;
      o.state = _, ti(t, r, o, l), p = t.memoizedState, d !== r || _ !== p || xt.current || An ? (typeof C == "function" && (Fs(t, n, C, r), p = t.memoizedState), (d = An || uu(t, n, d, r, _, p, w)) ? (R || typeof o.UNSAFE_componentWillMount != "function" && typeof o.componentWillMount != "function" || (typeof o.componentWillMount == "function" && o.componentWillMount(), typeof o.UNSAFE_componentWillMount == "function" && o.UNSAFE_componentWillMount()), typeof o.componentDidMount == "function" && (t.flags |= 4194308)) : (typeof o.componentDidMount == "function" && (t.flags |= 4194308), t.memoizedProps = r, t.memoizedState = p), o.props = r, o.state = p, o.context = w, r = d) : (typeof o.componentDidMount == "function" && (t.flags |= 4194308), r = !1);
    } else {
      o = t.stateNode, Fa(e, t), d = t.memoizedProps, w = t.type === t.elementType ? d : Kt(t.type, d), o.props = w, R = t.pendingProps, _ = o.context, p = n.contextType, typeof p == "object" && p !== null ? p = At(p) : (p = kt(n) ? Kn : at.current, p = gr(t, p));
      var F = n.getDerivedStateFromProps;
      (C = typeof F == "function" || typeof o.getSnapshotBeforeUpdate == "function") || typeof o.UNSAFE_componentWillReceiveProps != "function" && typeof o.componentWillReceiveProps != "function" || (d !== R || _ !== p) && du(t, o, r, p), An = !1, _ = t.memoizedState, o.state = _, ti(t, r, o, l);
      var B = t.memoizedState;
      d !== R || _ !== B || xt.current || An ? (typeof F == "function" && (Fs(t, n, F, r), B = t.memoizedState), (w = An || uu(t, n, w, r, _, B, p) || !1) ? (C || typeof o.UNSAFE_componentWillUpdate != "function" && typeof o.componentWillUpdate != "function" || (typeof o.componentWillUpdate == "function" && o.componentWillUpdate(r, B, p), typeof o.UNSAFE_componentWillUpdate == "function" && o.UNSAFE_componentWillUpdate(r, B, p)), typeof o.componentDidUpdate == "function" && (t.flags |= 4), typeof o.getSnapshotBeforeUpdate == "function" && (t.flags |= 1024)) : (typeof o.componentDidUpdate != "function" || d === e.memoizedProps && _ === e.memoizedState || (t.flags |= 4), typeof o.getSnapshotBeforeUpdate != "function" || d === e.memoizedProps && _ === e.memoizedState || (t.flags |= 1024), t.memoizedProps = r, t.memoizedState = B), o.props = r, o.state = B, o.context = p, r = w) : (typeof o.componentDidUpdate != "function" || d === e.memoizedProps && _ === e.memoizedState || (t.flags |= 4), typeof o.getSnapshotBeforeUpdate != "function" || d === e.memoizedProps && _ === e.memoizedState || (t.flags |= 1024), r = !1);
    }
    return Hs(e, t, n, r, i, l);
  }
  function Hs(e, t, n, r, l, i) {
    ku(e, t);
    var o = (t.flags & 128) !== 0;
    if (!r && !o) return l && Ca(t, n, !1), wn(e, t, i);
    r = t.stateNode, Zd.current = t;
    var d = o && typeof n.getDerivedStateFromError != "function" ? null : r.render();
    return t.flags |= 1, e !== null && o ? (t.child = Sr(t, e.child, null, i), t.child = Sr(t, null, d, i)) : pt(e, t, d, i), t.memoizedState = r.state, l && Ca(t, n, !0), t.child;
  }
  function ju(e) {
    var t = e.stateNode;
    t.pendingContext ? Ea(e, t.pendingContext, t.pendingContext !== t.context) : t.context && Ea(e, t.context, !1), _s(e, t.containerInfo);
  }
  function Nu(e, t, n, r, l) {
    return kr(), ws(l), t.flags |= 256, pt(e, t, n, r), t.child;
  }
  var Vs = { dehydrated: null, treeContext: null, retryLane: 0 };
  function Qs(e) {
    return { baseLanes: e, cachePool: null, transitions: null };
  }
  function Eu(e, t, n) {
    var r = t.pendingProps, l = We.current, i = !1, o = (t.flags & 128) !== 0, d;
    if ((d = o) || (d = e !== null && e.memoizedState === null ? !1 : (l & 2) !== 0), d ? (i = !0, t.flags &= -129) : (e === null || e.memoizedState !== null) && (l |= 1), De(We, l & 1), e === null)
      return gs(t), e = t.memoizedState, e !== null && (e = e.dehydrated, e !== null) ? ((t.mode & 1) === 0 ? t.lanes = 1 : e.data === "$!" ? t.lanes = 8 : t.lanes = 1073741824, null) : (o = r.children, e = r.fallback, i ? (r = t.mode, i = t.child, o = { mode: "hidden", children: o }, (r & 1) === 0 && i !== null ? (i.childLanes = 0, i.pendingProps = o) : i = Si(o, r, 0, null), e = nr(e, r, n, null), i.return = t, e.return = t, i.sibling = e, t.child = i, t.child.memoizedState = Qs(n), t.memoizedState = Vs, e) : Ks(t, o));
    if (l = e.memoizedState, l !== null && (d = l.dehydrated, d !== null)) return qd(e, t, o, r, d, l, n);
    if (i) {
      i = r.fallback, o = t.mode, l = e.child, d = l.sibling;
      var p = { mode: "hidden", children: r.children };
      return (o & 1) === 0 && t.child !== l ? (r = t.child, r.childLanes = 0, r.pendingProps = p, t.deletions = null) : (r = Bn(l, p), r.subtreeFlags = l.subtreeFlags & 14680064), d !== null ? i = Bn(d, i) : (i = nr(i, o, n, null), i.flags |= 2), i.return = t, r.return = t, r.sibling = i, t.child = r, r = i, i = t.child, o = e.child.memoizedState, o = o === null ? Qs(n) : { baseLanes: o.baseLanes | n, cachePool: null, transitions: o.transitions }, i.memoizedState = o, i.childLanes = e.childLanes & ~n, t.memoizedState = Vs, r;
    }
    return i = e.child, e = i.sibling, r = Bn(i, { mode: "visible", children: r.children }), (t.mode & 1) === 0 && (r.lanes = n), r.return = t, r.sibling = null, e !== null && (n = t.deletions, n === null ? (t.deletions = [e], t.flags |= 16) : n.push(e)), t.child = r, t.memoizedState = null, r;
  }
  function Ks(e, t) {
    return t = Si({ mode: "visible", children: t }, e.mode, 0, null), t.return = e, e.child = t;
  }
  function ui(e, t, n, r) {
    return r !== null && ws(r), Sr(t, e.child, null, n), e = Ks(t, t.pendingProps.children), e.flags |= 2, t.memoizedState = null, e;
  }
  function qd(e, t, n, r, l, i, o) {
    if (n)
      return t.flags & 256 ? (t.flags &= -257, r = Us(Error(u(422))), ui(e, t, o, r)) : t.memoizedState !== null ? (t.child = e.child, t.flags |= 128, null) : (i = r.fallback, l = t.mode, r = Si({ mode: "visible", children: r.children }, l, 0, null), i = nr(i, l, o, null), i.flags |= 2, r.return = t, i.return = t, r.sibling = i, t.child = r, (t.mode & 1) !== 0 && Sr(t, e.child, null, o), t.child.memoizedState = Qs(o), t.memoizedState = Vs, i);
    if ((t.mode & 1) === 0) return ui(e, t, o, null);
    if (l.data === "$!") {
      if (r = l.nextSibling && l.nextSibling.dataset, r) var d = r.dgst;
      return r = d, i = Error(u(419)), r = Us(i, r, void 0), ui(e, t, o, r);
    }
    if (d = (o & e.childLanes) !== 0, St || d) {
      if (r = et, r !== null) {
        switch (o & -o) {
          case 4:
            l = 2;
            break;
          case 16:
            l = 8;
            break;
          case 64:
          case 128:
          case 256:
          case 512:
          case 1024:
          case 2048:
          case 4096:
          case 8192:
          case 16384:
          case 32768:
          case 65536:
          case 131072:
          case 262144:
          case 524288:
          case 1048576:
          case 2097152:
          case 4194304:
          case 8388608:
          case 16777216:
          case 33554432:
          case 67108864:
            l = 32;
            break;
          case 536870912:
            l = 268435456;
            break;
          default:
            l = 0;
        }
        l = (l & (r.suspendedLanes | o)) !== 0 ? 0 : l, l !== 0 && l !== i.retryLane && (i.retryLane = l, yn(e, l), Gt(r, e, l, -1));
      }
      return ao(), r = Us(Error(u(421))), ui(e, t, o, r);
    }
    return l.data === "$?" ? (t.flags |= 128, t.child = e.child, t = df.bind(null, e), l._reactRetry = t, null) : (e = i.treeContext, Pt = Pn(l.nextSibling), Mt = t, Be = !0, Qt = null, e !== null && (Tt[zt++] = mn, Tt[zt++] = vn, Tt[zt++] = Yn, mn = e.id, vn = e.overflow, Yn = t), t = Ks(t, r.children), t.flags |= 4096, t);
  }
  function _u(e, t, n) {
    e.lanes |= t;
    var r = e.alternate;
    r !== null && (r.lanes |= t), js(e.return, t, n);
  }
  function Ys(e, t, n, r, l) {
    var i = e.memoizedState;
    i === null ? e.memoizedState = { isBackwards: t, rendering: null, renderingStartTime: 0, last: r, tail: n, tailMode: l } : (i.isBackwards = t, i.rendering = null, i.renderingStartTime = 0, i.last = r, i.tail = n, i.tailMode = l);
  }
  function Cu(e, t, n) {
    var r = t.pendingProps, l = r.revealOrder, i = r.tail;
    if (pt(e, t, r.children, n), r = We.current, (r & 2) !== 0) r = r & 1 | 2, t.flags |= 128;
    else {
      if (e !== null && (e.flags & 128) !== 0) e: for (e = t.child; e !== null; ) {
        if (e.tag === 13) e.memoizedState !== null && _u(e, n, t);
        else if (e.tag === 19) _u(e, n, t);
        else if (e.child !== null) {
          e.child.return = e, e = e.child;
          continue;
        }
        if (e === t) break e;
        for (; e.sibling === null; ) {
          if (e.return === null || e.return === t) break e;
          e = e.return;
        }
        e.sibling.return = e.return, e = e.sibling;
      }
      r &= 1;
    }
    if (De(We, r), (t.mode & 1) === 0) t.memoizedState = null;
    else switch (l) {
      case "forwards":
        for (n = t.child, l = null; n !== null; ) e = n.alternate, e !== null && ni(e) === null && (l = n), n = n.sibling;
        n = l, n === null ? (l = t.child, t.child = null) : (l = n.sibling, n.sibling = null), Ys(t, !1, l, n, i);
        break;
      case "backwards":
        for (n = null, l = t.child, t.child = null; l !== null; ) {
          if (e = l.alternate, e !== null && ni(e) === null) {
            t.child = l;
            break;
          }
          e = l.sibling, l.sibling = n, n = l, l = e;
        }
        Ys(t, !0, n, null, i);
        break;
      case "together":
        Ys(t, !1, null, null, void 0);
        break;
      default:
        t.memoizedState = null;
    }
    return t.child;
  }
  function ci(e, t) {
    (t.mode & 1) === 0 && e !== null && (e.alternate = null, t.alternate = null, t.flags |= 2);
  }
  function wn(e, t, n) {
    if (e !== null && (t.dependencies = e.dependencies), Jn |= t.lanes, (n & t.childLanes) === 0) return null;
    if (e !== null && t.child !== e.child) throw Error(u(153));
    if (t.child !== null) {
      for (e = t.child, n = Bn(e, e.pendingProps), t.child = n, n.return = t; e.sibling !== null; ) e = e.sibling, n = n.sibling = Bn(e, e.pendingProps), n.return = t;
      n.sibling = null;
    }
    return t.child;
  }
  function Jd(e, t, n) {
    switch (t.tag) {
      case 3:
        ju(t), kr();
        break;
      case 5:
        Ba(t);
        break;
      case 1:
        kt(t.type) && Kl(t);
        break;
      case 4:
        _s(t, t.stateNode.containerInfo);
        break;
      case 10:
        var r = t.type._context, l = t.memoizedProps.value;
        De(Jl, r._currentValue), r._currentValue = l;
        break;
      case 13:
        if (r = t.memoizedState, r !== null)
          return r.dehydrated !== null ? (De(We, We.current & 1), t.flags |= 128, null) : (n & t.child.childLanes) !== 0 ? Eu(e, t, n) : (De(We, We.current & 1), e = wn(e, t, n), e !== null ? e.sibling : null);
        De(We, We.current & 1);
        break;
      case 19:
        if (r = (n & t.childLanes) !== 0, (e.flags & 128) !== 0) {
          if (r) return Cu(e, t, n);
          t.flags |= 128;
        }
        if (l = t.memoizedState, l !== null && (l.rendering = null, l.tail = null, l.lastEffect = null), De(We, We.current), r) break;
        return null;
      case 22:
      case 23:
        return t.lanes = 0, xu(e, t, n);
    }
    return wn(e, t, n);
  }
  var Ru, Xs, Mu, Pu;
  Ru = function(e, t) {
    for (var n = t.child; n !== null; ) {
      if (n.tag === 5 || n.tag === 6) e.appendChild(n.stateNode);
      else if (n.tag !== 4 && n.child !== null) {
        n.child.return = n, n = n.child;
        continue;
      }
      if (n === t) break;
      for (; n.sibling === null; ) {
        if (n.return === null || n.return === t) return;
        n = n.return;
      }
      n.sibling.return = n.return, n = n.sibling;
    }
  }, Xs = function() {
  }, Mu = function(e, t, n, r) {
    var l = e.memoizedProps;
    if (l !== r) {
      e = t.stateNode, Zn(nn.current);
      var i = null;
      switch (n) {
        case "input":
          l = Ge(e, l), r = Ge(e, r), i = [];
          break;
        case "select":
          l = z({}, l, { value: void 0 }), r = z({}, r, { value: void 0 }), i = [];
          break;
        case "textarea":
          l = _t(e, l), r = _t(e, r), i = [];
          break;
        default:
          typeof l.onClick != "function" && typeof r.onClick == "function" && (e.onclick = Hl);
      }
      cn(n, r);
      var o;
      n = null;
      for (w in l) if (!r.hasOwnProperty(w) && l.hasOwnProperty(w) && l[w] != null) if (w === "style") {
        var d = l[w];
        for (o in d) d.hasOwnProperty(o) && (n || (n = {}), n[o] = "");
      } else w !== "dangerouslySetInnerHTML" && w !== "children" && w !== "suppressContentEditableWarning" && w !== "suppressHydrationWarning" && w !== "autoFocus" && (k.hasOwnProperty(w) ? i || (i = []) : (i = i || []).push(w, null));
      for (w in r) {
        var p = r[w];
        if (d = l != null ? l[w] : void 0, r.hasOwnProperty(w) && p !== d && (p != null || d != null)) if (w === "style") if (d) {
          for (o in d) !d.hasOwnProperty(o) || p && p.hasOwnProperty(o) || (n || (n = {}), n[o] = "");
          for (o in p) p.hasOwnProperty(o) && d[o] !== p[o] && (n || (n = {}), n[o] = p[o]);
        } else n || (i || (i = []), i.push(
          w,
          n
        )), n = p;
        else w === "dangerouslySetInnerHTML" ? (p = p ? p.__html : void 0, d = d ? d.__html : void 0, p != null && d !== p && (i = i || []).push(w, p)) : w === "children" ? typeof p != "string" && typeof p != "number" || (i = i || []).push(w, "" + p) : w !== "suppressContentEditableWarning" && w !== "suppressHydrationWarning" && (k.hasOwnProperty(w) ? (p != null && w === "onScroll" && Fe("scroll", e), i || d === p || (i = [])) : (i = i || []).push(w, p));
      }
      n && (i = i || []).push("style", n);
      var w = i;
      (t.updateQueue = w) && (t.flags |= 4);
    }
  }, Pu = function(e, t, n, r) {
    n !== r && (t.flags |= 4);
  };
  function pl(e, t) {
    if (!Be) switch (e.tailMode) {
      case "hidden":
        t = e.tail;
        for (var n = null; t !== null; ) t.alternate !== null && (n = t), t = t.sibling;
        n === null ? e.tail = null : n.sibling = null;
        break;
      case "collapsed":
        n = e.tail;
        for (var r = null; n !== null; ) n.alternate !== null && (r = n), n = n.sibling;
        r === null ? t || e.tail === null ? e.tail = null : e.tail.sibling = null : r.sibling = null;
    }
  }
  function ct(e) {
    var t = e.alternate !== null && e.alternate.child === e.child, n = 0, r = 0;
    if (t) for (var l = e.child; l !== null; ) n |= l.lanes | l.childLanes, r |= l.subtreeFlags & 14680064, r |= l.flags & 14680064, l.return = e, l = l.sibling;
    else for (l = e.child; l !== null; ) n |= l.lanes | l.childLanes, r |= l.subtreeFlags, r |= l.flags, l.return = e, l = l.sibling;
    return e.subtreeFlags |= r, e.childLanes = n, t;
  }
  function bd(e, t, n) {
    var r = t.pendingProps;
    switch (vs(t), t.tag) {
      case 2:
      case 16:
      case 15:
      case 0:
      case 11:
      case 7:
      case 8:
      case 12:
      case 9:
      case 14:
        return ct(t), null;
      case 1:
        return kt(t.type) && Ql(), ct(t), null;
      case 3:
        return r = t.stateNode, Er(), $e(xt), $e(at), Ms(), r.pendingContext && (r.context = r.pendingContext, r.pendingContext = null), (e === null || e.child === null) && (Zl(t) ? t.flags |= 4 : e === null || e.memoizedState.isDehydrated && (t.flags & 256) === 0 || (t.flags |= 1024, Qt !== null && (io(Qt), Qt = null))), Xs(e, t), ct(t), null;
      case 5:
        Cs(t);
        var l = Zn(al.current);
        if (n = t.type, e !== null && t.stateNode != null) Mu(e, t, n, r, l), e.ref !== t.ref && (t.flags |= 512, t.flags |= 2097152);
        else {
          if (!r) {
            if (t.stateNode === null) throw Error(u(166));
            return ct(t), null;
          }
          if (e = Zn(nn.current), Zl(t)) {
            r = t.stateNode, n = t.type;
            var i = t.memoizedProps;
            switch (r[tn] = t, r[rl] = i, e = (t.mode & 1) !== 0, n) {
              case "dialog":
                Fe("cancel", r), Fe("close", r);
                break;
              case "iframe":
              case "object":
              case "embed":
                Fe("load", r);
                break;
              case "video":
              case "audio":
                for (l = 0; l < el.length; l++) Fe(el[l], r);
                break;
              case "source":
                Fe("error", r);
                break;
              case "img":
              case "image":
              case "link":
                Fe(
                  "error",
                  r
                ), Fe("load", r);
                break;
              case "details":
                Fe("toggle", r);
                break;
              case "input":
                Pe(r, i), Fe("invalid", r);
                break;
              case "select":
                r._wrapperState = { wasMultiple: !!i.multiple }, Fe("invalid", r);
                break;
              case "textarea":
                $t(r, i), Fe("invalid", r);
            }
            cn(n, i), l = null;
            for (var o in i) if (i.hasOwnProperty(o)) {
              var d = i[o];
              o === "children" ? typeof d == "string" ? r.textContent !== d && (i.suppressHydrationWarning !== !0 && Wl(r.textContent, d, e), l = ["children", d]) : typeof d == "number" && r.textContent !== "" + d && (i.suppressHydrationWarning !== !0 && Wl(
                r.textContent,
                d,
                e
              ), l = ["children", "" + d]) : k.hasOwnProperty(o) && d != null && o === "onScroll" && Fe("scroll", r);
            }
            switch (n) {
              case "input":
                he(r), rt(r, i, !0);
                break;
              case "textarea":
                he(r), on(r);
                break;
              case "select":
              case "option":
                break;
              default:
                typeof i.onClick == "function" && (r.onclick = Hl);
            }
            r = l, t.updateQueue = r, r !== null && (t.flags |= 4);
          } else {
            o = l.nodeType === 9 ? l : l.ownerDocument, e === "http://www.w3.org/1999/xhtml" && (e = vt(n)), e === "http://www.w3.org/1999/xhtml" ? n === "script" ? (e = o.createElement("div"), e.innerHTML = "<script><\/script>", e = e.removeChild(e.firstChild)) : typeof r.is == "string" ? e = o.createElement(n, { is: r.is }) : (e = o.createElement(n), n === "select" && (o = e, r.multiple ? o.multiple = !0 : r.size && (o.size = r.size))) : e = o.createElementNS(e, n), e[tn] = t, e[rl] = r, Ru(e, t, !1, !1), t.stateNode = e;
            e: {
              switch (o = dn(n, r), n) {
                case "dialog":
                  Fe("cancel", e), Fe("close", e), l = r;
                  break;
                case "iframe":
                case "object":
                case "embed":
                  Fe("load", e), l = r;
                  break;
                case "video":
                case "audio":
                  for (l = 0; l < el.length; l++) Fe(el[l], e);
                  l = r;
                  break;
                case "source":
                  Fe("error", e), l = r;
                  break;
                case "img":
                case "image":
                case "link":
                  Fe(
                    "error",
                    e
                  ), Fe("load", e), l = r;
                  break;
                case "details":
                  Fe("toggle", e), l = r;
                  break;
                case "input":
                  Pe(e, r), l = Ge(e, r), Fe("invalid", e);
                  break;
                case "option":
                  l = r;
                  break;
                case "select":
                  e._wrapperState = { wasMultiple: !!r.multiple }, l = z({}, r, { value: void 0 }), Fe("invalid", e);
                  break;
                case "textarea":
                  $t(e, r), l = _t(e, r), Fe("invalid", e);
                  break;
                default:
                  l = r;
              }
              cn(n, l), d = l;
              for (i in d) if (d.hasOwnProperty(i)) {
                var p = d[i];
                i === "style" ? un(e, p) : i === "dangerouslySetInnerHTML" ? (p = p ? p.__html : void 0, p != null && kn(e, p)) : i === "children" ? typeof p == "string" ? (n !== "textarea" || p !== "") && lt(e, p) : typeof p == "number" && lt(e, "" + p) : i !== "suppressContentEditableWarning" && i !== "suppressHydrationWarning" && i !== "autoFocus" && (k.hasOwnProperty(i) ? p != null && i === "onScroll" && Fe("scroll", e) : p != null && Re(e, i, p, o));
              }
              switch (n) {
                case "input":
                  he(e), rt(e, r, !1);
                  break;
                case "textarea":
                  he(e), on(e);
                  break;
                case "option":
                  r.value != null && e.setAttribute("value", "" + re(r.value));
                  break;
                case "select":
                  e.multiple = !!r.multiple, i = r.value, i != null ? mt(e, !!r.multiple, i, !1) : r.defaultValue != null && mt(
                    e,
                    !!r.multiple,
                    r.defaultValue,
                    !0
                  );
                  break;
                default:
                  typeof l.onClick == "function" && (e.onclick = Hl);
              }
              switch (n) {
                case "button":
                case "input":
                case "select":
                case "textarea":
                  r = !!r.autoFocus;
                  break e;
                case "img":
                  r = !0;
                  break e;
                default:
                  r = !1;
              }
            }
            r && (t.flags |= 4);
          }
          t.ref !== null && (t.flags |= 512, t.flags |= 2097152);
        }
        return ct(t), null;
      case 6:
        if (e && t.stateNode != null) Pu(e, t, e.memoizedProps, r);
        else {
          if (typeof r != "string" && t.stateNode === null) throw Error(u(166));
          if (n = Zn(al.current), Zn(nn.current), Zl(t)) {
            if (r = t.stateNode, n = t.memoizedProps, r[tn] = t, (i = r.nodeValue !== n) && (e = Mt, e !== null)) switch (e.tag) {
              case 3:
                Wl(r.nodeValue, n, (e.mode & 1) !== 0);
                break;
              case 5:
                e.memoizedProps.suppressHydrationWarning !== !0 && Wl(r.nodeValue, n, (e.mode & 1) !== 0);
            }
            i && (t.flags |= 4);
          } else r = (n.nodeType === 9 ? n : n.ownerDocument).createTextNode(r), r[tn] = t, t.stateNode = r;
        }
        return ct(t), null;
      case 13:
        if ($e(We), r = t.memoizedState, e === null || e.memoizedState !== null && e.memoizedState.dehydrated !== null) {
          if (Be && Pt !== null && (t.mode & 1) !== 0 && (t.flags & 128) === 0) za(), kr(), t.flags |= 98560, i = !1;
          else if (i = Zl(t), r !== null && r.dehydrated !== null) {
            if (e === null) {
              if (!i) throw Error(u(318));
              if (i = t.memoizedState, i = i !== null ? i.dehydrated : null, !i) throw Error(u(317));
              i[tn] = t;
            } else kr(), (t.flags & 128) === 0 && (t.memoizedState = null), t.flags |= 4;
            ct(t), i = !1;
          } else Qt !== null && (io(Qt), Qt = null), i = !0;
          if (!i) return t.flags & 65536 ? t : null;
        }
        return (t.flags & 128) !== 0 ? (t.lanes = n, t) : (r = r !== null, r !== (e !== null && e.memoizedState !== null) && r && (t.child.flags |= 8192, (t.mode & 1) !== 0 && (e === null || (We.current & 1) !== 0 ? qe === 0 && (qe = 3) : ao())), t.updateQueue !== null && (t.flags |= 4), ct(t), null);
      case 4:
        return Er(), Xs(e, t), e === null && tl(t.stateNode.containerInfo), ct(t), null;
      case 10:
        return Ss(t.type._context), ct(t), null;
      case 17:
        return kt(t.type) && Ql(), ct(t), null;
      case 19:
        if ($e(We), i = t.memoizedState, i === null) return ct(t), null;
        if (r = (t.flags & 128) !== 0, o = i.rendering, o === null) if (r) pl(i, !1);
        else {
          if (qe !== 0 || e !== null && (e.flags & 128) !== 0) for (e = t.child; e !== null; ) {
            if (o = ni(e), o !== null) {
              for (t.flags |= 128, pl(i, !1), r = o.updateQueue, r !== null && (t.updateQueue = r, t.flags |= 4), t.subtreeFlags = 0, r = n, n = t.child; n !== null; ) i = n, e = r, i.flags &= 14680066, o = i.alternate, o === null ? (i.childLanes = 0, i.lanes = e, i.child = null, i.subtreeFlags = 0, i.memoizedProps = null, i.memoizedState = null, i.updateQueue = null, i.dependencies = null, i.stateNode = null) : (i.childLanes = o.childLanes, i.lanes = o.lanes, i.child = o.child, i.subtreeFlags = 0, i.deletions = null, i.memoizedProps = o.memoizedProps, i.memoizedState = o.memoizedState, i.updateQueue = o.updateQueue, i.type = o.type, e = o.dependencies, i.dependencies = e === null ? null : { lanes: e.lanes, firstContext: e.firstContext }), n = n.sibling;
              return De(We, We.current & 1 | 2), t.child;
            }
            e = e.sibling;
          }
          i.tail !== null && Qe() > Mr && (t.flags |= 128, r = !0, pl(i, !1), t.lanes = 4194304);
        }
        else {
          if (!r) if (e = ni(o), e !== null) {
            if (t.flags |= 128, r = !0, n = e.updateQueue, n !== null && (t.updateQueue = n, t.flags |= 4), pl(i, !0), i.tail === null && i.tailMode === "hidden" && !o.alternate && !Be) return ct(t), null;
          } else 2 * Qe() - i.renderingStartTime > Mr && n !== 1073741824 && (t.flags |= 128, r = !0, pl(i, !1), t.lanes = 4194304);
          i.isBackwards ? (o.sibling = t.child, t.child = o) : (n = i.last, n !== null ? n.sibling = o : t.child = o, i.last = o);
        }
        return i.tail !== null ? (t = i.tail, i.rendering = t, i.tail = t.sibling, i.renderingStartTime = Qe(), t.sibling = null, n = We.current, De(We, r ? n & 1 | 2 : n & 1), t) : (ct(t), null);
      case 22:
      case 23:
        return oo(), r = t.memoizedState !== null, e !== null && e.memoizedState !== null !== r && (t.flags |= 8192), r && (t.mode & 1) !== 0 ? (Lt & 1073741824) !== 0 && (ct(t), t.subtreeFlags & 6 && (t.flags |= 8192)) : ct(t), null;
      case 24:
        return null;
      case 25:
        return null;
    }
    throw Error(u(156, t.tag));
  }
  function ef(e, t) {
    switch (vs(t), t.tag) {
      case 1:
        return kt(t.type) && Ql(), e = t.flags, e & 65536 ? (t.flags = e & -65537 | 128, t) : null;
      case 3:
        return Er(), $e(xt), $e(at), Ms(), e = t.flags, (e & 65536) !== 0 && (e & 128) === 0 ? (t.flags = e & -65537 | 128, t) : null;
      case 5:
        return Cs(t), null;
      case 13:
        if ($e(We), e = t.memoizedState, e !== null && e.dehydrated !== null) {
          if (t.alternate === null) throw Error(u(340));
          kr();
        }
        return e = t.flags, e & 65536 ? (t.flags = e & -65537 | 128, t) : null;
      case 19:
        return $e(We), null;
      case 4:
        return Er(), null;
      case 10:
        return Ss(t.type._context), null;
      case 22:
      case 23:
        return oo(), null;
      case 24:
        return null;
      default:
        return null;
    }
  }
  var di = !1, dt = !1, tf = typeof WeakSet == "function" ? WeakSet : Set, U = null;
  function Cr(e, t) {
    var n = e.ref;
    if (n !== null) if (typeof n == "function") try {
      n(null);
    } catch (r) {
      Ve(e, t, r);
    }
    else n.current = null;
  }
  function Gs(e, t, n) {
    try {
      n();
    } catch (r) {
      Ve(e, t, r);
    }
  }
  var Lu = !1;
  function nf(e, t) {
    if (os = Ll, e = ua(), bi(e)) {
      if ("selectionStart" in e) var n = { start: e.selectionStart, end: e.selectionEnd };
      else e: {
        n = (n = e.ownerDocument) && n.defaultView || window;
        var r = n.getSelection && n.getSelection();
        if (r && r.rangeCount !== 0) {
          n = r.anchorNode;
          var l = r.anchorOffset, i = r.focusNode;
          r = r.focusOffset;
          try {
            n.nodeType, i.nodeType;
          } catch {
            n = null;
            break e;
          }
          var o = 0, d = -1, p = -1, w = 0, C = 0, R = e, _ = null;
          t: for (; ; ) {
            for (var F; R !== n || l !== 0 && R.nodeType !== 3 || (d = o + l), R !== i || r !== 0 && R.nodeType !== 3 || (p = o + r), R.nodeType === 3 && (o += R.nodeValue.length), (F = R.firstChild) !== null; )
              _ = R, R = F;
            for (; ; ) {
              if (R === e) break t;
              if (_ === n && ++w === l && (d = o), _ === i && ++C === r && (p = o), (F = R.nextSibling) !== null) break;
              R = _, _ = R.parentNode;
            }
            R = F;
          }
          n = d === -1 || p === -1 ? null : { start: d, end: p };
        } else n = null;
      }
      n = n || { start: 0, end: 0 };
    } else n = null;
    for (as = { focusedElem: e, selectionRange: n }, Ll = !1, U = t; U !== null; ) if (t = U, e = t.child, (t.subtreeFlags & 1028) !== 0 && e !== null) e.return = t, U = e;
    else for (; U !== null; ) {
      t = U;
      try {
        var B = t.alternate;
        if ((t.flags & 1024) !== 0) switch (t.tag) {
          case 0:
          case 11:
          case 15:
            break;
          case 1:
            if (B !== null) {
              var W = B.memoizedProps, Ke = B.memoizedState, v = t.stateNode, m = v.getSnapshotBeforeUpdate(t.elementType === t.type ? W : Kt(t.type, W), Ke);
              v.__reactInternalSnapshotBeforeUpdate = m;
            }
            break;
          case 3:
            var g = t.stateNode.containerInfo;
            g.nodeType === 1 ? g.textContent = "" : g.nodeType === 9 && g.documentElement && g.removeChild(g.documentElement);
            break;
          case 5:
          case 6:
          case 4:
          case 17:
            break;
          default:
            throw Error(u(163));
        }
      } catch (M) {
        Ve(t, t.return, M);
      }
      if (e = t.sibling, e !== null) {
        e.return = t.return, U = e;
        break;
      }
      U = t.return;
    }
    return B = Lu, Lu = !1, B;
  }
  function hl(e, t, n) {
    var r = t.updateQueue;
    if (r = r !== null ? r.lastEffect : null, r !== null) {
      var l = r = r.next;
      do {
        if ((l.tag & e) === e) {
          var i = l.destroy;
          l.destroy = void 0, i !== void 0 && Gs(t, n, i);
        }
        l = l.next;
      } while (l !== r);
    }
  }
  function fi(e, t) {
    if (t = t.updateQueue, t = t !== null ? t.lastEffect : null, t !== null) {
      var n = t = t.next;
      do {
        if ((n.tag & e) === e) {
          var r = n.create;
          n.destroy = r();
        }
        n = n.next;
      } while (n !== t);
    }
  }
  function Zs(e) {
    var t = e.ref;
    if (t !== null) {
      var n = e.stateNode;
      switch (e.tag) {
        case 5:
          e = n;
          break;
        default:
          e = n;
      }
      typeof t == "function" ? t(e) : t.current = e;
    }
  }
  function Tu(e) {
    var t = e.alternate;
    t !== null && (e.alternate = null, Tu(t)), e.child = null, e.deletions = null, e.sibling = null, e.tag === 5 && (t = e.stateNode, t !== null && (delete t[tn], delete t[rl], delete t[fs], delete t[Fd], delete t[$d])), e.stateNode = null, e.return = null, e.dependencies = null, e.memoizedProps = null, e.memoizedState = null, e.pendingProps = null, e.stateNode = null, e.updateQueue = null;
  }
  function zu(e) {
    return e.tag === 5 || e.tag === 3 || e.tag === 4;
  }
  function Au(e) {
    e: for (; ; ) {
      for (; e.sibling === null; ) {
        if (e.return === null || zu(e.return)) return null;
        e = e.return;
      }
      for (e.sibling.return = e.return, e = e.sibling; e.tag !== 5 && e.tag !== 6 && e.tag !== 18; ) {
        if (e.flags & 2 || e.child === null || e.tag === 4) continue e;
        e.child.return = e, e = e.child;
      }
      if (!(e.flags & 2)) return e.stateNode;
    }
  }
  function qs(e, t, n) {
    var r = e.tag;
    if (r === 5 || r === 6) e = e.stateNode, t ? n.nodeType === 8 ? n.parentNode.insertBefore(e, t) : n.insertBefore(e, t) : (n.nodeType === 8 ? (t = n.parentNode, t.insertBefore(e, n)) : (t = n, t.appendChild(e)), n = n._reactRootContainer, n != null || t.onclick !== null || (t.onclick = Hl));
    else if (r !== 4 && (e = e.child, e !== null)) for (qs(e, t, n), e = e.sibling; e !== null; ) qs(e, t, n), e = e.sibling;
  }
  function Js(e, t, n) {
    var r = e.tag;
    if (r === 5 || r === 6) e = e.stateNode, t ? n.insertBefore(e, t) : n.appendChild(e);
    else if (r !== 4 && (e = e.child, e !== null)) for (Js(e, t, n), e = e.sibling; e !== null; ) Js(e, t, n), e = e.sibling;
  }
  var st = null, Yt = !1;
  function In(e, t, n) {
    for (n = n.child; n !== null; ) Ou(e, t, n), n = n.sibling;
  }
  function Ou(e, t, n) {
    if (en && typeof en.onCommitFiberUnmount == "function") try {
      en.onCommitFiberUnmount(El, n);
    } catch {
    }
    switch (n.tag) {
      case 5:
        dt || Cr(n, t);
      case 6:
        var r = st, l = Yt;
        st = null, In(e, t, n), st = r, Yt = l, st !== null && (Yt ? (e = st, n = n.stateNode, e.nodeType === 8 ? e.parentNode.removeChild(n) : e.removeChild(n)) : st.removeChild(n.stateNode));
        break;
      case 18:
        st !== null && (Yt ? (e = st, n = n.stateNode, e.nodeType === 8 ? ds(e.parentNode, n) : e.nodeType === 1 && ds(e, n), Kr(e)) : ds(st, n.stateNode));
        break;
      case 4:
        r = st, l = Yt, st = n.stateNode.containerInfo, Yt = !0, In(e, t, n), st = r, Yt = l;
        break;
      case 0:
      case 11:
      case 14:
      case 15:
        if (!dt && (r = n.updateQueue, r !== null && (r = r.lastEffect, r !== null))) {
          l = r = r.next;
          do {
            var i = l, o = i.destroy;
            i = i.tag, o !== void 0 && ((i & 2) !== 0 || (i & 4) !== 0) && Gs(n, t, o), l = l.next;
          } while (l !== r);
        }
        In(e, t, n);
        break;
      case 1:
        if (!dt && (Cr(n, t), r = n.stateNode, typeof r.componentWillUnmount == "function")) try {
          r.props = n.memoizedProps, r.state = n.memoizedState, r.componentWillUnmount();
        } catch (d) {
          Ve(n, t, d);
        }
        In(e, t, n);
        break;
      case 21:
        In(e, t, n);
        break;
      case 22:
        n.mode & 1 ? (dt = (r = dt) || n.memoizedState !== null, In(e, t, n), dt = r) : In(e, t, n);
        break;
      default:
        In(e, t, n);
    }
  }
  function Iu(e) {
    var t = e.updateQueue;
    if (t !== null) {
      e.updateQueue = null;
      var n = e.stateNode;
      n === null && (n = e.stateNode = new tf()), t.forEach(function(r) {
        var l = ff.bind(null, e, r);
        n.has(r) || (n.add(r), r.then(l, l));
      });
    }
  }
  function Xt(e, t) {
    var n = t.deletions;
    if (n !== null) for (var r = 0; r < n.length; r++) {
      var l = n[r];
      try {
        var i = e, o = t, d = o;
        e: for (; d !== null; ) {
          switch (d.tag) {
            case 5:
              st = d.stateNode, Yt = !1;
              break e;
            case 3:
              st = d.stateNode.containerInfo, Yt = !0;
              break e;
            case 4:
              st = d.stateNode.containerInfo, Yt = !0;
              break e;
          }
          d = d.return;
        }
        if (st === null) throw Error(u(160));
        Ou(i, o, l), st = null, Yt = !1;
        var p = l.alternate;
        p !== null && (p.return = null), l.return = null;
      } catch (w) {
        Ve(l, t, w);
      }
    }
    if (t.subtreeFlags & 12854) for (t = t.child; t !== null; ) Du(t, e), t = t.sibling;
  }
  function Du(e, t) {
    var n = e.alternate, r = e.flags;
    switch (e.tag) {
      case 0:
      case 11:
      case 14:
      case 15:
        if (Xt(t, e), ln(e), r & 4) {
          try {
            hl(3, e, e.return), fi(3, e);
          } catch (W) {
            Ve(e, e.return, W);
          }
          try {
            hl(5, e, e.return);
          } catch (W) {
            Ve(e, e.return, W);
          }
        }
        break;
      case 1:
        Xt(t, e), ln(e), r & 512 && n !== null && Cr(n, n.return);
        break;
      case 5:
        if (Xt(t, e), ln(e), r & 512 && n !== null && Cr(n, n.return), e.flags & 32) {
          var l = e.stateNode;
          try {
            lt(l, "");
          } catch (W) {
            Ve(e, e.return, W);
          }
        }
        if (r & 4 && (l = e.stateNode, l != null)) {
          var i = e.memoizedProps, o = n !== null ? n.memoizedProps : i, d = e.type, p = e.updateQueue;
          if (e.updateQueue = null, p !== null) try {
            d === "input" && i.type === "radio" && i.name != null && sn(l, i), dn(d, o);
            var w = dn(d, i);
            for (o = 0; o < p.length; o += 2) {
              var C = p[o], R = p[o + 1];
              C === "style" ? un(l, R) : C === "dangerouslySetInnerHTML" ? kn(l, R) : C === "children" ? lt(l, R) : Re(l, C, R, w);
            }
            switch (d) {
              case "input":
                Oe(l, i);
                break;
              case "textarea":
                Ut(l, i);
                break;
              case "select":
                var _ = l._wrapperState.wasMultiple;
                l._wrapperState.wasMultiple = !!i.multiple;
                var F = i.value;
                F != null ? mt(l, !!i.multiple, F, !1) : _ !== !!i.multiple && (i.defaultValue != null ? mt(
                  l,
                  !!i.multiple,
                  i.defaultValue,
                  !0
                ) : mt(l, !!i.multiple, i.multiple ? [] : "", !1));
            }
            l[rl] = i;
          } catch (W) {
            Ve(e, e.return, W);
          }
        }
        break;
      case 6:
        if (Xt(t, e), ln(e), r & 4) {
          if (e.stateNode === null) throw Error(u(162));
          l = e.stateNode, i = e.memoizedProps;
          try {
            l.nodeValue = i;
          } catch (W) {
            Ve(e, e.return, W);
          }
        }
        break;
      case 3:
        if (Xt(t, e), ln(e), r & 4 && n !== null && n.memoizedState.isDehydrated) try {
          Kr(t.containerInfo);
        } catch (W) {
          Ve(e, e.return, W);
        }
        break;
      case 4:
        Xt(t, e), ln(e);
        break;
      case 13:
        Xt(t, e), ln(e), l = e.child, l.flags & 8192 && (i = l.memoizedState !== null, l.stateNode.isHidden = i, !i || l.alternate !== null && l.alternate.memoizedState !== null || (to = Qe())), r & 4 && Iu(e);
        break;
      case 22:
        if (C = n !== null && n.memoizedState !== null, e.mode & 1 ? (dt = (w = dt) || C, Xt(t, e), dt = w) : Xt(t, e), ln(e), r & 8192) {
          if (w = e.memoizedState !== null, (e.stateNode.isHidden = w) && !C && (e.mode & 1) !== 0) for (U = e, C = e.child; C !== null; ) {
            for (R = U = C; U !== null; ) {
              switch (_ = U, F = _.child, _.tag) {
                case 0:
                case 11:
                case 14:
                case 15:
                  hl(4, _, _.return);
                  break;
                case 1:
                  Cr(_, _.return);
                  var B = _.stateNode;
                  if (typeof B.componentWillUnmount == "function") {
                    r = _, n = _.return;
                    try {
                      t = r, B.props = t.memoizedProps, B.state = t.memoizedState, B.componentWillUnmount();
                    } catch (W) {
                      Ve(r, n, W);
                    }
                  }
                  break;
                case 5:
                  Cr(_, _.return);
                  break;
                case 22:
                  if (_.memoizedState !== null) {
                    Uu(R);
                    continue;
                  }
              }
              F !== null ? (F.return = _, U = F) : Uu(R);
            }
            C = C.sibling;
          }
          e: for (C = null, R = e; ; ) {
            if (R.tag === 5) {
              if (C === null) {
                C = R;
                try {
                  l = R.stateNode, w ? (i = l.style, typeof i.setProperty == "function" ? i.setProperty("display", "none", "important") : i.display = "none") : (d = R.stateNode, p = R.memoizedProps.style, o = p != null && p.hasOwnProperty("display") ? p.display : null, d.style.display = Or("display", o));
                } catch (W) {
                  Ve(e, e.return, W);
                }
              }
            } else if (R.tag === 6) {
              if (C === null) try {
                R.stateNode.nodeValue = w ? "" : R.memoizedProps;
              } catch (W) {
                Ve(e, e.return, W);
              }
            } else if ((R.tag !== 22 && R.tag !== 23 || R.memoizedState === null || R === e) && R.child !== null) {
              R.child.return = R, R = R.child;
              continue;
            }
            if (R === e) break e;
            for (; R.sibling === null; ) {
              if (R.return === null || R.return === e) break e;
              C === R && (C = null), R = R.return;
            }
            C === R && (C = null), R.sibling.return = R.return, R = R.sibling;
          }
        }
        break;
      case 19:
        Xt(t, e), ln(e), r & 4 && Iu(e);
        break;
      case 21:
        break;
      default:
        Xt(
          t,
          e
        ), ln(e);
    }
  }
  function ln(e) {
    var t = e.flags;
    if (t & 2) {
      try {
        e: {
          for (var n = e.return; n !== null; ) {
            if (zu(n)) {
              var r = n;
              break e;
            }
            n = n.return;
          }
          throw Error(u(160));
        }
        switch (r.tag) {
          case 5:
            var l = r.stateNode;
            r.flags & 32 && (lt(l, ""), r.flags &= -33);
            var i = Au(e);
            Js(e, i, l);
            break;
          case 3:
          case 4:
            var o = r.stateNode.containerInfo, d = Au(e);
            qs(e, d, o);
            break;
          default:
            throw Error(u(161));
        }
      } catch (p) {
        Ve(e, e.return, p);
      }
      e.flags &= -3;
    }
    t & 4096 && (e.flags &= -4097);
  }
  function rf(e, t, n) {
    U = e, Fu(e);
  }
  function Fu(e, t, n) {
    for (var r = (e.mode & 1) !== 0; U !== null; ) {
      var l = U, i = l.child;
      if (l.tag === 22 && r) {
        var o = l.memoizedState !== null || di;
        if (!o) {
          var d = l.alternate, p = d !== null && d.memoizedState !== null || dt;
          d = di;
          var w = dt;
          if (di = o, (dt = p) && !w) for (U = l; U !== null; ) o = U, p = o.child, o.tag === 22 && o.memoizedState !== null ? Bu(l) : p !== null ? (p.return = o, U = p) : Bu(l);
          for (; i !== null; ) U = i, Fu(i), i = i.sibling;
          U = l, di = d, dt = w;
        }
        $u(e);
      } else (l.subtreeFlags & 8772) !== 0 && i !== null ? (i.return = l, U = i) : $u(e);
    }
  }
  function $u(e) {
    for (; U !== null; ) {
      var t = U;
      if ((t.flags & 8772) !== 0) {
        var n = t.alternate;
        try {
          if ((t.flags & 8772) !== 0) switch (t.tag) {
            case 0:
            case 11:
            case 15:
              dt || fi(5, t);
              break;
            case 1:
              var r = t.stateNode;
              if (t.flags & 4 && !dt) if (n === null) r.componentDidMount();
              else {
                var l = t.elementType === t.type ? n.memoizedProps : Kt(t.type, n.memoizedProps);
                r.componentDidUpdate(l, n.memoizedState, r.__reactInternalSnapshotBeforeUpdate);
              }
              var i = t.updateQueue;
              i !== null && Ua(t, i, r);
              break;
            case 3:
              var o = t.updateQueue;
              if (o !== null) {
                if (n = null, t.child !== null) switch (t.child.tag) {
                  case 5:
                    n = t.child.stateNode;
                    break;
                  case 1:
                    n = t.child.stateNode;
                }
                Ua(t, o, n);
              }
              break;
            case 5:
              var d = t.stateNode;
              if (n === null && t.flags & 4) {
                n = d;
                var p = t.memoizedProps;
                switch (t.type) {
                  case "button":
                  case "input":
                  case "select":
                  case "textarea":
                    p.autoFocus && n.focus();
                    break;
                  case "img":
                    p.src && (n.src = p.src);
                }
              }
              break;
            case 6:
              break;
            case 4:
              break;
            case 12:
              break;
            case 13:
              if (t.memoizedState === null) {
                var w = t.alternate;
                if (w !== null) {
                  var C = w.memoizedState;
                  if (C !== null) {
                    var R = C.dehydrated;
                    R !== null && Kr(R);
                  }
                }
              }
              break;
            case 19:
            case 17:
            case 21:
            case 22:
            case 23:
            case 25:
              break;
            default:
              throw Error(u(163));
          }
          dt || t.flags & 512 && Zs(t);
        } catch (_) {
          Ve(t, t.return, _);
        }
      }
      if (t === e) {
        U = null;
        break;
      }
      if (n = t.sibling, n !== null) {
        n.return = t.return, U = n;
        break;
      }
      U = t.return;
    }
  }
  function Uu(e) {
    for (; U !== null; ) {
      var t = U;
      if (t === e) {
        U = null;
        break;
      }
      var n = t.sibling;
      if (n !== null) {
        n.return = t.return, U = n;
        break;
      }
      U = t.return;
    }
  }
  function Bu(e) {
    for (; U !== null; ) {
      var t = U;
      try {
        switch (t.tag) {
          case 0:
          case 11:
          case 15:
            var n = t.return;
            try {
              fi(4, t);
            } catch (p) {
              Ve(t, n, p);
            }
            break;
          case 1:
            var r = t.stateNode;
            if (typeof r.componentDidMount == "function") {
              var l = t.return;
              try {
                r.componentDidMount();
              } catch (p) {
                Ve(t, l, p);
              }
            }
            var i = t.return;
            try {
              Zs(t);
            } catch (p) {
              Ve(t, i, p);
            }
            break;
          case 5:
            var o = t.return;
            try {
              Zs(t);
            } catch (p) {
              Ve(t, o, p);
            }
        }
      } catch (p) {
        Ve(t, t.return, p);
      }
      if (t === e) {
        U = null;
        break;
      }
      var d = t.sibling;
      if (d !== null) {
        d.return = t.return, U = d;
        break;
      }
      U = t.return;
    }
  }
  var lf = Math.ceil, pi = ee.ReactCurrentDispatcher, bs = ee.ReactCurrentOwner, It = ee.ReactCurrentBatchConfig, je = 0, et = null, Ye = null, ot = 0, Lt = 0, Rr = Ln(0), qe = 0, ml = null, Jn = 0, hi = 0, eo = 0, vl = null, jt = null, to = 0, Mr = 1 / 0, xn = null, mi = !1, no = null, Dn = null, vi = !1, Fn = null, yi = 0, yl = 0, ro = null, gi = -1, wi = 0;
  function ht() {
    return (je & 6) !== 0 ? Qe() : gi !== -1 ? gi : gi = Qe();
  }
  function $n(e) {
    return (e.mode & 1) === 0 ? 1 : (je & 2) !== 0 && ot !== 0 ? ot & -ot : Bd.transition !== null ? (wi === 0 && (wi = Ao()), wi) : (e = Te, e !== 0 || (e = window.event, e = e === void 0 ? 16 : Ho(e.type)), e);
  }
  function Gt(e, t, n, r) {
    if (50 < yl) throw yl = 0, ro = null, Error(u(185));
    Br(e, n, r), ((je & 2) === 0 || e !== et) && (e === et && ((je & 2) === 0 && (hi |= n), qe === 4 && Un(e, ot)), Nt(e, r), n === 1 && je === 0 && (t.mode & 1) === 0 && (Mr = Qe() + 500, Yl && zn()));
  }
  function Nt(e, t) {
    var n = e.callbackNode;
    Bc(e, t);
    var r = Rl(e, e === et ? ot : 0);
    if (r === 0) n !== null && Le(n), e.callbackNode = null, e.callbackPriority = 0;
    else if (t = r & -r, e.callbackPriority !== t) {
      if (n != null && Le(n), t === 1) e.tag === 0 ? Ud(Hu.bind(null, e)) : Ra(Hu.bind(null, e)), Id(function() {
        (je & 6) === 0 && zn();
      }), n = null;
      else {
        switch (Oo(r)) {
          case 1:
            n = Ii;
            break;
          case 4:
            n = To;
            break;
          case 16:
            n = Nl;
            break;
          case 536870912:
            n = zo;
            break;
          default:
            n = Nl;
        }
        n = qu(n, Wu.bind(null, e));
      }
      e.callbackPriority = t, e.callbackNode = n;
    }
  }
  function Wu(e, t) {
    if (gi = -1, wi = 0, (je & 6) !== 0) throw Error(u(327));
    var n = e.callbackNode;
    if (Pr() && e.callbackNode !== n) return null;
    var r = Rl(e, e === et ? ot : 0);
    if (r === 0) return null;
    if ((r & 30) !== 0 || (r & e.expiredLanes) !== 0 || t) t = xi(e, r);
    else {
      t = r;
      var l = je;
      je |= 2;
      var i = Qu();
      (et !== e || ot !== t) && (xn = null, Mr = Qe() + 500, er(e, t));
      do
        try {
          af();
          break;
        } catch (d) {
          Vu(e, d);
        }
      while (!0);
      ks(), pi.current = i, je = l, Ye !== null ? t = 0 : (et = null, ot = 0, t = qe);
    }
    if (t !== 0) {
      if (t === 2 && (l = Di(e), l !== 0 && (r = l, t = lo(e, l))), t === 1) throw n = ml, er(e, 0), Un(e, r), Nt(e, Qe()), n;
      if (t === 6) Un(e, r);
      else {
        if (l = e.current.alternate, (r & 30) === 0 && !sf(l) && (t = xi(e, r), t === 2 && (i = Di(e), i !== 0 && (r = i, t = lo(e, i))), t === 1)) throw n = ml, er(e, 0), Un(e, r), Nt(e, Qe()), n;
        switch (e.finishedWork = l, e.finishedLanes = r, t) {
          case 0:
          case 1:
            throw Error(u(345));
          case 2:
            tr(e, jt, xn);
            break;
          case 3:
            if (Un(e, r), (r & 130023424) === r && (t = to + 500 - Qe(), 10 < t)) {
              if (Rl(e, 0) !== 0) break;
              if (l = e.suspendedLanes, (l & r) !== r) {
                ht(), e.pingedLanes |= e.suspendedLanes & l;
                break;
              }
              e.timeoutHandle = cs(tr.bind(null, e, jt, xn), t);
              break;
            }
            tr(e, jt, xn);
            break;
          case 4:
            if (Un(e, r), (r & 4194240) === r) break;
            for (t = e.eventTimes, l = -1; 0 < r; ) {
              var o = 31 - Ht(r);
              i = 1 << o, o = t[o], o > l && (l = o), r &= ~i;
            }
            if (r = l, r = Qe() - r, r = (120 > r ? 120 : 480 > r ? 480 : 1080 > r ? 1080 : 1920 > r ? 1920 : 3e3 > r ? 3e3 : 4320 > r ? 4320 : 1960 * lf(r / 1960)) - r, 10 < r) {
              e.timeoutHandle = cs(tr.bind(null, e, jt, xn), r);
              break;
            }
            tr(e, jt, xn);
            break;
          case 5:
            tr(e, jt, xn);
            break;
          default:
            throw Error(u(329));
        }
      }
    }
    return Nt(e, Qe()), e.callbackNode === n ? Wu.bind(null, e) : null;
  }
  function lo(e, t) {
    var n = vl;
    return e.current.memoizedState.isDehydrated && (er(e, t).flags |= 256), e = xi(e, t), e !== 2 && (t = jt, jt = n, t !== null && io(t)), e;
  }
  function io(e) {
    jt === null ? jt = e : jt.push.apply(jt, e);
  }
  function sf(e) {
    for (var t = e; ; ) {
      if (t.flags & 16384) {
        var n = t.updateQueue;
        if (n !== null && (n = n.stores, n !== null)) for (var r = 0; r < n.length; r++) {
          var l = n[r], i = l.getSnapshot;
          l = l.value;
          try {
            if (!Vt(i(), l)) return !1;
          } catch {
            return !1;
          }
        }
      }
      if (n = t.child, t.subtreeFlags & 16384 && n !== null) n.return = t, t = n;
      else {
        if (t === e) break;
        for (; t.sibling === null; ) {
          if (t.return === null || t.return === e) return !0;
          t = t.return;
        }
        t.sibling.return = t.return, t = t.sibling;
      }
    }
    return !0;
  }
  function Un(e, t) {
    for (t &= ~eo, t &= ~hi, e.suspendedLanes |= t, e.pingedLanes &= ~t, e = e.expirationTimes; 0 < t; ) {
      var n = 31 - Ht(t), r = 1 << n;
      e[n] = -1, t &= ~r;
    }
  }
  function Hu(e) {
    if ((je & 6) !== 0) throw Error(u(327));
    Pr();
    var t = Rl(e, 0);
    if ((t & 1) === 0) return Nt(e, Qe()), null;
    var n = xi(e, t);
    if (e.tag !== 0 && n === 2) {
      var r = Di(e);
      r !== 0 && (t = r, n = lo(e, r));
    }
    if (n === 1) throw n = ml, er(e, 0), Un(e, t), Nt(e, Qe()), n;
    if (n === 6) throw Error(u(345));
    return e.finishedWork = e.current.alternate, e.finishedLanes = t, tr(e, jt, xn), Nt(e, Qe()), null;
  }
  function so(e, t) {
    var n = je;
    je |= 1;
    try {
      return e(t);
    } finally {
      je = n, je === 0 && (Mr = Qe() + 500, Yl && zn());
    }
  }
  function bn(e) {
    Fn !== null && Fn.tag === 0 && (je & 6) === 0 && Pr();
    var t = je;
    je |= 1;
    var n = It.transition, r = Te;
    try {
      if (It.transition = null, Te = 1, e) return e();
    } finally {
      Te = r, It.transition = n, je = t, (je & 6) === 0 && zn();
    }
  }
  function oo() {
    Lt = Rr.current, $e(Rr);
  }
  function er(e, t) {
    e.finishedWork = null, e.finishedLanes = 0;
    var n = e.timeoutHandle;
    if (n !== -1 && (e.timeoutHandle = -1, Od(n)), Ye !== null) for (n = Ye.return; n !== null; ) {
      var r = n;
      switch (vs(r), r.tag) {
        case 1:
          r = r.type.childContextTypes, r != null && Ql();
          break;
        case 3:
          Er(), $e(xt), $e(at), Ms();
          break;
        case 5:
          Cs(r);
          break;
        case 4:
          Er();
          break;
        case 13:
          $e(We);
          break;
        case 19:
          $e(We);
          break;
        case 10:
          Ss(r.type._context);
          break;
        case 22:
        case 23:
          oo();
      }
      n = n.return;
    }
    if (et = e, Ye = e = Bn(e.current, null), ot = Lt = t, qe = 0, ml = null, eo = hi = Jn = 0, jt = vl = null, Gn !== null) {
      for (t = 0; t < Gn.length; t++) if (n = Gn[t], r = n.interleaved, r !== null) {
        n.interleaved = null;
        var l = r.next, i = n.pending;
        if (i !== null) {
          var o = i.next;
          i.next = l, r.next = o;
        }
        n.pending = r;
      }
      Gn = null;
    }
    return e;
  }
  function Vu(e, t) {
    do {
      var n = Ye;
      try {
        if (ks(), ri.current = oi, li) {
          for (var r = He.memoizedState; r !== null; ) {
            var l = r.queue;
            l !== null && (l.pending = null), r = r.next;
          }
          li = !1;
        }
        if (qn = 0, be = Ze = He = null, ul = !1, cl = 0, bs.current = null, n === null || n.return === null) {
          qe = 1, ml = t, Ye = null;
          break;
        }
        e: {
          var i = e, o = n.return, d = n, p = t;
          if (t = ot, d.flags |= 32768, p !== null && typeof p == "object" && typeof p.then == "function") {
            var w = p, C = d, R = C.tag;
            if ((C.mode & 1) === 0 && (R === 0 || R === 11 || R === 15)) {
              var _ = C.alternate;
              _ ? (C.updateQueue = _.updateQueue, C.memoizedState = _.memoizedState, C.lanes = _.lanes) : (C.updateQueue = null, C.memoizedState = null);
            }
            var F = mu(o);
            if (F !== null) {
              F.flags &= -257, vu(F, o, d, i, t), F.mode & 1 && hu(i, w, t), t = F, p = w;
              var B = t.updateQueue;
              if (B === null) {
                var W = /* @__PURE__ */ new Set();
                W.add(p), t.updateQueue = W;
              } else B.add(p);
              break e;
            } else {
              if ((t & 1) === 0) {
                hu(i, w, t), ao();
                break e;
              }
              p = Error(u(426));
            }
          } else if (Be && d.mode & 1) {
            var Ke = mu(o);
            if (Ke !== null) {
              (Ke.flags & 65536) === 0 && (Ke.flags |= 256), vu(Ke, o, d, i, t), ws(_r(p, d));
              break e;
            }
          }
          i = p = _r(p, d), qe !== 4 && (qe = 2), vl === null ? vl = [i] : vl.push(i), i = o;
          do {
            switch (i.tag) {
              case 3:
                i.flags |= 65536, t &= -t, i.lanes |= t;
                var v = fu(i, p, t);
                $a(i, v);
                break e;
              case 1:
                d = p;
                var m = i.type, g = i.stateNode;
                if ((i.flags & 128) === 0 && (typeof m.getDerivedStateFromError == "function" || g !== null && typeof g.componentDidCatch == "function" && (Dn === null || !Dn.has(g)))) {
                  i.flags |= 65536, t &= -t, i.lanes |= t;
                  var M = pu(i, d, t);
                  $a(i, M);
                  break e;
                }
            }
            i = i.return;
          } while (i !== null);
        }
        Yu(n);
      } catch (K) {
        t = K, Ye === n && n !== null && (Ye = n = n.return);
        continue;
      }
      break;
    } while (!0);
  }
  function Qu() {
    var e = pi.current;
    return pi.current = oi, e === null ? oi : e;
  }
  function ao() {
    (qe === 0 || qe === 3 || qe === 2) && (qe = 4), et === null || (Jn & 268435455) === 0 && (hi & 268435455) === 0 || Un(et, ot);
  }
  function xi(e, t) {
    var n = je;
    je |= 2;
    var r = Qu();
    (et !== e || ot !== t) && (xn = null, er(e, t));
    do
      try {
        of();
        break;
      } catch (l) {
        Vu(e, l);
      }
    while (!0);
    if (ks(), je = n, pi.current = r, Ye !== null) throw Error(u(261));
    return et = null, ot = 0, qe;
  }
  function of() {
    for (; Ye !== null; ) Ku(Ye);
  }
  function af() {
    for (; Ye !== null && !wt(); ) Ku(Ye);
  }
  function Ku(e) {
    var t = Zu(e.alternate, e, Lt);
    e.memoizedProps = e.pendingProps, t === null ? Yu(e) : Ye = t, bs.current = null;
  }
  function Yu(e) {
    var t = e;
    do {
      var n = t.alternate;
      if (e = t.return, (t.flags & 32768) === 0) {
        if (n = bd(n, t, Lt), n !== null) {
          Ye = n;
          return;
        }
      } else {
        if (n = ef(n, t), n !== null) {
          n.flags &= 32767, Ye = n;
          return;
        }
        if (e !== null) e.flags |= 32768, e.subtreeFlags = 0, e.deletions = null;
        else {
          qe = 6, Ye = null;
          return;
        }
      }
      if (t = t.sibling, t !== null) {
        Ye = t;
        return;
      }
      Ye = t = e;
    } while (t !== null);
    qe === 0 && (qe = 5);
  }
  function tr(e, t, n) {
    var r = Te, l = It.transition;
    try {
      It.transition = null, Te = 1, uf(e, t, n, r);
    } finally {
      It.transition = l, Te = r;
    }
    return null;
  }
  function uf(e, t, n, r) {
    do
      Pr();
    while (Fn !== null);
    if ((je & 6) !== 0) throw Error(u(327));
    n = e.finishedWork;
    var l = e.finishedLanes;
    if (n === null) return null;
    if (e.finishedWork = null, e.finishedLanes = 0, n === e.current) throw Error(u(177));
    e.callbackNode = null, e.callbackPriority = 0;
    var i = n.lanes | n.childLanes;
    if (Wc(e, i), e === et && (Ye = et = null, ot = 0), (n.subtreeFlags & 2064) === 0 && (n.flags & 2064) === 0 || vi || (vi = !0, qu(Nl, function() {
      return Pr(), null;
    })), i = (n.flags & 15990) !== 0, (n.subtreeFlags & 15990) !== 0 || i) {
      i = It.transition, It.transition = null;
      var o = Te;
      Te = 1;
      var d = je;
      je |= 4, bs.current = null, nf(e, n), Du(n, e), Rd(as), Ll = !!os, as = os = null, e.current = n, rf(n), fn(), je = d, Te = o, It.transition = i;
    } else e.current = n;
    if (vi && (vi = !1, Fn = e, yi = l), i = e.pendingLanes, i === 0 && (Dn = null), Ic(n.stateNode), Nt(e, Qe()), t !== null) for (r = e.onRecoverableError, n = 0; n < t.length; n++) l = t[n], r(l.value, { componentStack: l.stack, digest: l.digest });
    if (mi) throw mi = !1, e = no, no = null, e;
    return (yi & 1) !== 0 && e.tag !== 0 && Pr(), i = e.pendingLanes, (i & 1) !== 0 ? e === ro ? yl++ : (yl = 0, ro = e) : yl = 0, zn(), null;
  }
  function Pr() {
    if (Fn !== null) {
      var e = Oo(yi), t = It.transition, n = Te;
      try {
        if (It.transition = null, Te = 16 > e ? 16 : e, Fn === null) var r = !1;
        else {
          if (e = Fn, Fn = null, yi = 0, (je & 6) !== 0) throw Error(u(331));
          var l = je;
          for (je |= 4, U = e.current; U !== null; ) {
            var i = U, o = i.child;
            if ((U.flags & 16) !== 0) {
              var d = i.deletions;
              if (d !== null) {
                for (var p = 0; p < d.length; p++) {
                  var w = d[p];
                  for (U = w; U !== null; ) {
                    var C = U;
                    switch (C.tag) {
                      case 0:
                      case 11:
                      case 15:
                        hl(8, C, i);
                    }
                    var R = C.child;
                    if (R !== null) R.return = C, U = R;
                    else for (; U !== null; ) {
                      C = U;
                      var _ = C.sibling, F = C.return;
                      if (Tu(C), C === w) {
                        U = null;
                        break;
                      }
                      if (_ !== null) {
                        _.return = F, U = _;
                        break;
                      }
                      U = F;
                    }
                  }
                }
                var B = i.alternate;
                if (B !== null) {
                  var W = B.child;
                  if (W !== null) {
                    B.child = null;
                    do {
                      var Ke = W.sibling;
                      W.sibling = null, W = Ke;
                    } while (W !== null);
                  }
                }
                U = i;
              }
            }
            if ((i.subtreeFlags & 2064) !== 0 && o !== null) o.return = i, U = o;
            else e: for (; U !== null; ) {
              if (i = U, (i.flags & 2048) !== 0) switch (i.tag) {
                case 0:
                case 11:
                case 15:
                  hl(9, i, i.return);
              }
              var v = i.sibling;
              if (v !== null) {
                v.return = i.return, U = v;
                break e;
              }
              U = i.return;
            }
          }
          var m = e.current;
          for (U = m; U !== null; ) {
            o = U;
            var g = o.child;
            if ((o.subtreeFlags & 2064) !== 0 && g !== null) g.return = o, U = g;
            else e: for (o = m; U !== null; ) {
              if (d = U, (d.flags & 2048) !== 0) try {
                switch (d.tag) {
                  case 0:
                  case 11:
                  case 15:
                    fi(9, d);
                }
              } catch (K) {
                Ve(d, d.return, K);
              }
              if (d === o) {
                U = null;
                break e;
              }
              var M = d.sibling;
              if (M !== null) {
                M.return = d.return, U = M;
                break e;
              }
              U = d.return;
            }
          }
          if (je = l, zn(), en && typeof en.onPostCommitFiberRoot == "function") try {
            en.onPostCommitFiberRoot(El, e);
          } catch {
          }
          r = !0;
        }
        return r;
      } finally {
        Te = n, It.transition = t;
      }
    }
    return !1;
  }
  function Xu(e, t, n) {
    t = _r(n, t), t = fu(e, t, 1), e = On(e, t, 1), t = ht(), e !== null && (Br(e, 1, t), Nt(e, t));
  }
  function Ve(e, t, n) {
    if (e.tag === 3) Xu(e, e, n);
    else for (; t !== null; ) {
      if (t.tag === 3) {
        Xu(t, e, n);
        break;
      } else if (t.tag === 1) {
        var r = t.stateNode;
        if (typeof t.type.getDerivedStateFromError == "function" || typeof r.componentDidCatch == "function" && (Dn === null || !Dn.has(r))) {
          e = _r(n, e), e = pu(t, e, 1), t = On(t, e, 1), e = ht(), t !== null && (Br(t, 1, e), Nt(t, e));
          break;
        }
      }
      t = t.return;
    }
  }
  function cf(e, t, n) {
    var r = e.pingCache;
    r !== null && r.delete(t), t = ht(), e.pingedLanes |= e.suspendedLanes & n, et === e && (ot & n) === n && (qe === 4 || qe === 3 && (ot & 130023424) === ot && 500 > Qe() - to ? er(e, 0) : eo |= n), Nt(e, t);
  }
  function Gu(e, t) {
    t === 0 && ((e.mode & 1) === 0 ? t = 1 : (t = Cl, Cl <<= 1, (Cl & 130023424) === 0 && (Cl = 4194304)));
    var n = ht();
    e = yn(e, t), e !== null && (Br(e, t, n), Nt(e, n));
  }
  function df(e) {
    var t = e.memoizedState, n = 0;
    t !== null && (n = t.retryLane), Gu(e, n);
  }
  function ff(e, t) {
    var n = 0;
    switch (e.tag) {
      case 13:
        var r = e.stateNode, l = e.memoizedState;
        l !== null && (n = l.retryLane);
        break;
      case 19:
        r = e.stateNode;
        break;
      default:
        throw Error(u(314));
    }
    r !== null && r.delete(t), Gu(e, n);
  }
  var Zu;
  Zu = function(e, t, n) {
    if (e !== null) if (e.memoizedProps !== t.pendingProps || xt.current) St = !0;
    else {
      if ((e.lanes & n) === 0 && (t.flags & 128) === 0) return St = !1, Jd(e, t, n);
      St = (e.flags & 131072) !== 0;
    }
    else St = !1, Be && (t.flags & 1048576) !== 0 && Ma(t, Gl, t.index);
    switch (t.lanes = 0, t.tag) {
      case 2:
        var r = t.type;
        ci(e, t), e = t.pendingProps;
        var l = gr(t, at.current);
        Nr(t, n), l = Ts(null, t, r, e, l, n);
        var i = zs();
        return t.flags |= 1, typeof l == "object" && l !== null && typeof l.render == "function" && l.$$typeof === void 0 ? (t.tag = 1, t.memoizedState = null, t.updateQueue = null, kt(r) ? (i = !0, Kl(t)) : i = !1, t.memoizedState = l.state !== null && l.state !== void 0 ? l.state : null, Es(t), l.updater = ai, t.stateNode = l, l._reactInternals = t, $s(t, r, e, n), t = Hs(null, t, r, !0, i, n)) : (t.tag = 0, Be && i && ms(t), pt(null, t, l, n), t = t.child), t;
      case 16:
        r = t.elementType;
        e: {
          switch (ci(e, t), e = t.pendingProps, l = r._init, r = l(r._payload), t.type = r, l = t.tag = hf(r), e = Kt(r, e), l) {
            case 0:
              t = Ws(null, t, r, e, n);
              break e;
            case 1:
              t = Su(null, t, r, e, n);
              break e;
            case 11:
              t = yu(null, t, r, e, n);
              break e;
            case 14:
              t = gu(null, t, r, Kt(r.type, e), n);
              break e;
          }
          throw Error(u(
            306,
            r,
            ""
          ));
        }
        return t;
      case 0:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), Ws(e, t, r, l, n);
      case 1:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), Su(e, t, r, l, n);
      case 3:
        e: {
          if (ju(t), e === null) throw Error(u(387));
          r = t.pendingProps, i = t.memoizedState, l = i.element, Fa(e, t), ti(t, r, null, n);
          var o = t.memoizedState;
          if (r = o.element, i.isDehydrated) if (i = { element: r, isDehydrated: !1, cache: o.cache, pendingSuspenseBoundaries: o.pendingSuspenseBoundaries, transitions: o.transitions }, t.updateQueue.baseState = i, t.memoizedState = i, t.flags & 256) {
            l = _r(Error(u(423)), t), t = Nu(e, t, r, n, l);
            break e;
          } else if (r !== l) {
            l = _r(Error(u(424)), t), t = Nu(e, t, r, n, l);
            break e;
          } else for (Pt = Pn(t.stateNode.containerInfo.firstChild), Mt = t, Be = !0, Qt = null, n = Ia(t, null, r, n), t.child = n; n; ) n.flags = n.flags & -3 | 4096, n = n.sibling;
          else {
            if (kr(), r === l) {
              t = wn(e, t, n);
              break e;
            }
            pt(e, t, r, n);
          }
          t = t.child;
        }
        return t;
      case 5:
        return Ba(t), e === null && gs(t), r = t.type, l = t.pendingProps, i = e !== null ? e.memoizedProps : null, o = l.children, us(r, l) ? o = null : i !== null && us(r, i) && (t.flags |= 32), ku(e, t), pt(e, t, o, n), t.child;
      case 6:
        return e === null && gs(t), null;
      case 13:
        return Eu(e, t, n);
      case 4:
        return _s(t, t.stateNode.containerInfo), r = t.pendingProps, e === null ? t.child = Sr(t, null, r, n) : pt(e, t, r, n), t.child;
      case 11:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), yu(e, t, r, l, n);
      case 7:
        return pt(e, t, t.pendingProps, n), t.child;
      case 8:
        return pt(e, t, t.pendingProps.children, n), t.child;
      case 12:
        return pt(e, t, t.pendingProps.children, n), t.child;
      case 10:
        e: {
          if (r = t.type._context, l = t.pendingProps, i = t.memoizedProps, o = l.value, De(Jl, r._currentValue), r._currentValue = o, i !== null) if (Vt(i.value, o)) {
            if (i.children === l.children && !xt.current) {
              t = wn(e, t, n);
              break e;
            }
          } else for (i = t.child, i !== null && (i.return = t); i !== null; ) {
            var d = i.dependencies;
            if (d !== null) {
              o = i.child;
              for (var p = d.firstContext; p !== null; ) {
                if (p.context === r) {
                  if (i.tag === 1) {
                    p = gn(-1, n & -n), p.tag = 2;
                    var w = i.updateQueue;
                    if (w !== null) {
                      w = w.shared;
                      var C = w.pending;
                      C === null ? p.next = p : (p.next = C.next, C.next = p), w.pending = p;
                    }
                  }
                  i.lanes |= n, p = i.alternate, p !== null && (p.lanes |= n), js(
                    i.return,
                    n,
                    t
                  ), d.lanes |= n;
                  break;
                }
                p = p.next;
              }
            } else if (i.tag === 10) o = i.type === t.type ? null : i.child;
            else if (i.tag === 18) {
              if (o = i.return, o === null) throw Error(u(341));
              o.lanes |= n, d = o.alternate, d !== null && (d.lanes |= n), js(o, n, t), o = i.sibling;
            } else o = i.child;
            if (o !== null) o.return = i;
            else for (o = i; o !== null; ) {
              if (o === t) {
                o = null;
                break;
              }
              if (i = o.sibling, i !== null) {
                i.return = o.return, o = i;
                break;
              }
              o = o.return;
            }
            i = o;
          }
          pt(e, t, l.children, n), t = t.child;
        }
        return t;
      case 9:
        return l = t.type, r = t.pendingProps.children, Nr(t, n), l = At(l), r = r(l), t.flags |= 1, pt(e, t, r, n), t.child;
      case 14:
        return r = t.type, l = Kt(r, t.pendingProps), l = Kt(r.type, l), gu(e, t, r, l, n);
      case 15:
        return wu(e, t, t.type, t.pendingProps, n);
      case 17:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), ci(e, t), t.tag = 1, kt(r) ? (e = !0, Kl(t)) : e = !1, Nr(t, n), cu(t, r, l), $s(t, r, l, n), Hs(null, t, r, !0, e, n);
      case 19:
        return Cu(e, t, n);
      case 22:
        return xu(e, t, n);
    }
    throw Error(u(156, t.tag));
  };
  function qu(e, t) {
    return $r(e, t);
  }
  function pf(e, t, n, r) {
    this.tag = e, this.key = n, this.sibling = this.child = this.return = this.stateNode = this.type = this.elementType = null, this.index = 0, this.ref = null, this.pendingProps = t, this.dependencies = this.memoizedState = this.updateQueue = this.memoizedProps = null, this.mode = r, this.subtreeFlags = this.flags = 0, this.deletions = null, this.childLanes = this.lanes = 0, this.alternate = null;
  }
  function Dt(e, t, n, r) {
    return new pf(e, t, n, r);
  }
  function uo(e) {
    return e = e.prototype, !(!e || !e.isReactComponent);
  }
  function hf(e) {
    if (typeof e == "function") return uo(e) ? 1 : 0;
    if (e != null) {
      if (e = e.$$typeof, e === Ee) return 11;
      if (e === Me) return 14;
    }
    return 2;
  }
  function Bn(e, t) {
    var n = e.alternate;
    return n === null ? (n = Dt(e.tag, t, e.key, e.mode), n.elementType = e.elementType, n.type = e.type, n.stateNode = e.stateNode, n.alternate = e, e.alternate = n) : (n.pendingProps = t, n.type = e.type, n.flags = 0, n.subtreeFlags = 0, n.deletions = null), n.flags = e.flags & 14680064, n.childLanes = e.childLanes, n.lanes = e.lanes, n.child = e.child, n.memoizedProps = e.memoizedProps, n.memoizedState = e.memoizedState, n.updateQueue = e.updateQueue, t = e.dependencies, n.dependencies = t === null ? null : { lanes: t.lanes, firstContext: t.firstContext }, n.sibling = e.sibling, n.index = e.index, n.ref = e.ref, n;
  }
  function ki(e, t, n, r, l, i) {
    var o = 2;
    if (r = e, typeof e == "function") uo(e) && (o = 1);
    else if (typeof e == "string") o = 5;
    else e: switch (e) {
      case $:
        return nr(n.children, l, i, t);
      case E:
        o = 8, l |= 8;
        break;
      case oe:
        return e = Dt(12, n, t, l | 2), e.elementType = oe, e.lanes = i, e;
      case ve:
        return e = Dt(13, n, t, l), e.elementType = ve, e.lanes = i, e;
      case ce:
        return e = Dt(19, n, t, l), e.elementType = ce, e.lanes = i, e;
      case se:
        return Si(n, l, i, t);
      default:
        if (typeof e == "object" && e !== null) switch (e.$$typeof) {
          case Y:
            o = 10;
            break e;
          case pe:
            o = 9;
            break e;
          case Ee:
            o = 11;
            break e;
          case Me:
            o = 14;
            break e;
          case _e:
            o = 16, r = null;
            break e;
        }
        throw Error(u(130, e == null ? e : typeof e, ""));
    }
    return t = Dt(o, n, t, l), t.elementType = e, t.type = r, t.lanes = i, t;
  }
  function nr(e, t, n, r) {
    return e = Dt(7, e, r, t), e.lanes = n, e;
  }
  function Si(e, t, n, r) {
    return e = Dt(22, e, r, t), e.elementType = se, e.lanes = n, e.stateNode = { isHidden: !1 }, e;
  }
  function co(e, t, n) {
    return e = Dt(6, e, null, t), e.lanes = n, e;
  }
  function fo(e, t, n) {
    return t = Dt(4, e.children !== null ? e.children : [], e.key, t), t.lanes = n, t.stateNode = { containerInfo: e.containerInfo, pendingChildren: null, implementation: e.implementation }, t;
  }
  function mf(e, t, n, r, l) {
    this.tag = t, this.containerInfo = e, this.finishedWork = this.pingCache = this.current = this.pendingChildren = null, this.timeoutHandle = -1, this.callbackNode = this.pendingContext = this.context = null, this.callbackPriority = 0, this.eventTimes = Fi(0), this.expirationTimes = Fi(-1), this.entangledLanes = this.finishedLanes = this.mutableReadLanes = this.expiredLanes = this.pingedLanes = this.suspendedLanes = this.pendingLanes = 0, this.entanglements = Fi(0), this.identifierPrefix = r, this.onRecoverableError = l, this.mutableSourceEagerHydrationData = null;
  }
  function po(e, t, n, r, l, i, o, d, p) {
    return e = new mf(e, t, n, d, p), t === 1 ? (t = 1, i === !0 && (t |= 8)) : t = 0, i = Dt(3, null, null, t), e.current = i, i.stateNode = e, i.memoizedState = { element: r, isDehydrated: n, cache: null, transitions: null, pendingSuspenseBoundaries: null }, Es(i), e;
  }
  function vf(e, t, n) {
    var r = 3 < arguments.length && arguments[3] !== void 0 ? arguments[3] : null;
    return { $$typeof: ge, key: r == null ? null : "" + r, children: e, containerInfo: t, implementation: n };
  }
  function Ju(e) {
    if (!e) return Tn;
    e = e._reactInternals;
    e: {
      if (gt(e) !== e || e.tag !== 1) throw Error(u(170));
      var t = e;
      do {
        switch (t.tag) {
          case 3:
            t = t.stateNode.context;
            break e;
          case 1:
            if (kt(t.type)) {
              t = t.stateNode.__reactInternalMemoizedMergedChildContext;
              break e;
            }
        }
        t = t.return;
      } while (t !== null);
      throw Error(u(171));
    }
    if (e.tag === 1) {
      var n = e.type;
      if (kt(n)) return _a(e, n, t);
    }
    return t;
  }
  function bu(e, t, n, r, l, i, o, d, p) {
    return e = po(n, r, !0, e, l, i, o, d, p), e.context = Ju(null), n = e.current, r = ht(), l = $n(n), i = gn(r, l), i.callback = t ?? null, On(n, i, l), e.current.lanes = l, Br(e, l, r), Nt(e, r), e;
  }
  function ji(e, t, n, r) {
    var l = t.current, i = ht(), o = $n(l);
    return n = Ju(n), t.context === null ? t.context = n : t.pendingContext = n, t = gn(i, o), t.payload = { element: e }, r = r === void 0 ? null : r, r !== null && (t.callback = r), e = On(l, t, o), e !== null && (Gt(e, l, o, i), ei(e, l, o)), o;
  }
  function Ni(e) {
    if (e = e.current, !e.child) return null;
    switch (e.child.tag) {
      case 5:
        return e.child.stateNode;
      default:
        return e.child.stateNode;
    }
  }
  function ec(e, t) {
    if (e = e.memoizedState, e !== null && e.dehydrated !== null) {
      var n = e.retryLane;
      e.retryLane = n !== 0 && n < t ? n : t;
    }
  }
  function ho(e, t) {
    ec(e, t), (e = e.alternate) && ec(e, t);
  }
  function yf() {
    return null;
  }
  var tc = typeof reportError == "function" ? reportError : function(e) {
    console.error(e);
  };
  function mo(e) {
    this._internalRoot = e;
  }
  Ei.prototype.render = mo.prototype.render = function(e) {
    var t = this._internalRoot;
    if (t === null) throw Error(u(409));
    ji(e, t, null, null);
  }, Ei.prototype.unmount = mo.prototype.unmount = function() {
    var e = this._internalRoot;
    if (e !== null) {
      this._internalRoot = null;
      var t = e.containerInfo;
      bn(function() {
        ji(null, e, null, null);
      }), t[pn] = null;
    }
  };
  function Ei(e) {
    this._internalRoot = e;
  }
  Ei.prototype.unstable_scheduleHydration = function(e) {
    if (e) {
      var t = Fo();
      e = { blockedOn: null, target: e, priority: t };
      for (var n = 0; n < Cn.length && t !== 0 && t < Cn[n].priority; n++) ;
      Cn.splice(n, 0, e), n === 0 && Bo(e);
    }
  };
  function vo(e) {
    return !(!e || e.nodeType !== 1 && e.nodeType !== 9 && e.nodeType !== 11);
  }
  function _i(e) {
    return !(!e || e.nodeType !== 1 && e.nodeType !== 9 && e.nodeType !== 11 && (e.nodeType !== 8 || e.nodeValue !== " react-mount-point-unstable "));
  }
  function nc() {
  }
  function gf(e, t, n, r, l) {
    if (l) {
      if (typeof r == "function") {
        var i = r;
        r = function() {
          var w = Ni(o);
          i.call(w);
        };
      }
      var o = bu(t, r, e, 0, null, !1, !1, "", nc);
      return e._reactRootContainer = o, e[pn] = o.current, tl(e.nodeType === 8 ? e.parentNode : e), bn(), o;
    }
    for (; l = e.lastChild; ) e.removeChild(l);
    if (typeof r == "function") {
      var d = r;
      r = function() {
        var w = Ni(p);
        d.call(w);
      };
    }
    var p = po(e, 0, !1, null, null, !1, !1, "", nc);
    return e._reactRootContainer = p, e[pn] = p.current, tl(e.nodeType === 8 ? e.parentNode : e), bn(function() {
      ji(t, p, n, r);
    }), p;
  }
  function Ci(e, t, n, r, l) {
    var i = n._reactRootContainer;
    if (i) {
      var o = i;
      if (typeof l == "function") {
        var d = l;
        l = function() {
          var p = Ni(o);
          d.call(p);
        };
      }
      ji(t, o, e, l);
    } else o = gf(n, t, e, l, r);
    return Ni(o);
  }
  Io = function(e) {
    switch (e.tag) {
      case 3:
        var t = e.stateNode;
        if (t.current.memoizedState.isDehydrated) {
          var n = Ur(t.pendingLanes);
          n !== 0 && ($i(t, n | 1), Nt(t, Qe()), (je & 6) === 0 && (Mr = Qe() + 500, zn()));
        }
        break;
      case 13:
        bn(function() {
          var r = yn(e, 1);
          if (r !== null) {
            var l = ht();
            Gt(r, e, 1, l);
          }
        }), ho(e, 1);
    }
  }, Ui = function(e) {
    if (e.tag === 13) {
      var t = yn(e, 134217728);
      if (t !== null) {
        var n = ht();
        Gt(t, e, 134217728, n);
      }
      ho(e, 134217728);
    }
  }, Do = function(e) {
    if (e.tag === 13) {
      var t = $n(e), n = yn(e, t);
      if (n !== null) {
        var r = ht();
        Gt(n, e, t, r);
      }
      ho(e, t);
    }
  }, Fo = function() {
    return Te;
  }, $o = function(e, t) {
    var n = Te;
    try {
      return Te = e, t();
    } finally {
      Te = n;
    }
  }, Vn = function(e, t, n) {
    switch (t) {
      case "input":
        if (Oe(e, n), t = n.name, n.type === "radio" && t != null) {
          for (n = e; n.parentNode; ) n = n.parentNode;
          for (n = n.querySelectorAll("input[name=" + JSON.stringify("" + t) + '][type="radio"]'), t = 0; t < n.length; t++) {
            var r = n[t];
            if (r !== e && r.form === e.form) {
              var l = Vl(r);
              if (!l) throw Error(u(90));
              xe(r), Oe(r, l);
            }
          }
        }
        break;
      case "textarea":
        Ut(e, n);
        break;
      case "select":
        t = n.value, t != null && mt(e, !!n.multiple, t, !1);
    }
  }, Sl = so, A = bn;
  var wf = { usingClientEntryPoint: !1, Events: [ll, vr, Vl, Ir, kl, so] }, gl = { findFiberByHostInstance: Qn, bundleType: 0, version: "18.3.1", rendererPackageName: "react-dom" }, xf = { bundleType: gl.bundleType, version: gl.version, rendererPackageName: gl.rendererPackageName, rendererConfig: gl.rendererConfig, overrideHookState: null, overrideHookStateDeletePath: null, overrideHookStateRenamePath: null, overrideProps: null, overridePropsDeletePath: null, overridePropsRenamePath: null, setErrorHandler: null, setSuspenseHandler: null, scheduleUpdate: null, currentDispatcherRef: ee.ReactCurrentDispatcher, findHostInstanceByFiber: function(e) {
    return e = Dr(e), e === null ? null : e.stateNode;
  }, findFiberByHostInstance: gl.findFiberByHostInstance || yf, findHostInstancesForRefresh: null, scheduleRefresh: null, scheduleRoot: null, setRefreshHandler: null, getCurrentFiber: null, reconcilerVersion: "18.3.1-next-f1338f8080-20240426" };
  if (typeof __REACT_DEVTOOLS_GLOBAL_HOOK__ < "u") {
    var Ri = __REACT_DEVTOOLS_GLOBAL_HOOK__;
    if (!Ri.isDisabled && Ri.supportsFiber) try {
      El = Ri.inject(xf), en = Ri;
    } catch {
    }
  }
  return Et.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED = wf, Et.createPortal = function(e, t) {
    var n = 2 < arguments.length && arguments[2] !== void 0 ? arguments[2] : null;
    if (!vo(t)) throw Error(u(200));
    return vf(e, t, null, n);
  }, Et.createRoot = function(e, t) {
    if (!vo(e)) throw Error(u(299));
    var n = !1, r = "", l = tc;
    return t != null && (t.unstable_strictMode === !0 && (n = !0), t.identifierPrefix !== void 0 && (r = t.identifierPrefix), t.onRecoverableError !== void 0 && (l = t.onRecoverableError)), t = po(e, 1, !1, null, null, n, !1, r, l), e[pn] = t.current, tl(e.nodeType === 8 ? e.parentNode : e), new mo(t);
  }, Et.findDOMNode = function(e) {
    if (e == null) return null;
    if (e.nodeType === 1) return e;
    var t = e._reactInternals;
    if (t === void 0)
      throw typeof e.render == "function" ? Error(u(188)) : (e = Object.keys(e).join(","), Error(u(268, e)));
    return e = Dr(t), e = e === null ? null : e.stateNode, e;
  }, Et.flushSync = function(e) {
    return bn(e);
  }, Et.hydrate = function(e, t, n) {
    if (!_i(t)) throw Error(u(200));
    return Ci(null, e, t, !0, n);
  }, Et.hydrateRoot = function(e, t, n) {
    if (!vo(e)) throw Error(u(405));
    var r = n != null && n.hydratedSources || null, l = !1, i = "", o = tc;
    if (n != null && (n.unstable_strictMode === !0 && (l = !0), n.identifierPrefix !== void 0 && (i = n.identifierPrefix), n.onRecoverableError !== void 0 && (o = n.onRecoverableError)), t = bu(t, null, e, 1, n ?? null, l, !1, i, o), e[pn] = t.current, tl(e), r) for (e = 0; e < r.length; e++) n = r[e], l = n._getVersion, l = l(n._source), t.mutableSourceEagerHydrationData == null ? t.mutableSourceEagerHydrationData = [n, l] : t.mutableSourceEagerHydrationData.push(
      n,
      l
    );
    return new Ei(t);
  }, Et.render = function(e, t, n) {
    if (!_i(t)) throw Error(u(200));
    return Ci(null, e, t, !1, n);
  }, Et.unmountComponentAtNode = function(e) {
    if (!_i(e)) throw Error(u(40));
    return e._reactRootContainer ? (bn(function() {
      Ci(null, null, e, !1, function() {
        e._reactRootContainer = null, e[pn] = null;
      });
    }), !0) : !1;
  }, Et.unstable_batchedUpdates = so, Et.unstable_renderSubtreeIntoContainer = function(e, t, n, r) {
    if (!_i(n)) throw Error(u(200));
    if (e == null || e._reactInternals === void 0) throw Error(u(38));
    return Ci(e, t, n, !1, r);
  }, Et.version = "18.3.1-next-f1338f8080-20240426", Et;
}
var cc;
function Nc() {
  if (cc) return wo.exports;
  cc = 1;
  function a() {
    if (!(typeof __REACT_DEVTOOLS_GLOBAL_HOOK__ > "u" || typeof __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE != "function"))
      try {
        __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE(a);
      } catch (f) {
        console.error(f);
      }
  }
  return a(), wo.exports = Mf(), wo.exports;
}
var dc;
function Pf() {
  if (dc) return Mi;
  dc = 1;
  var a = Nc();
  return Mi.createRoot = a.createRoot, Mi.hydrateRoot = a.hydrateRoot, Mi;
}
var Lf = Pf();
const Tf = new URL(
  /* @vite-ignore */
  ["..", "..", "assets", "icons", ""].join("/"),
  import.meta.url
).href;
function Xe({ name: a, className: f = "", style: u }) {
  return /* @__PURE__ */ s.jsx("i", { className: `i ${f}`, style: { "--src": `url(${Tf}${a}.svg)`, ...u } });
}
const Ec = (a) => T.useMemo(() => Sf(a), [a]);
function Ar({ name: a, className: f }) {
  return /* @__PURE__ */ s.jsx("span", { className: f, dangerouslySetInnerHTML: { __html: Ec(a) } });
}
var fc = Nc();
const zf = { cmd: "⌘", shift: "⇧", alt: "⌥", option: "⌥", ctrl: "⌃", enter: "↵", return: "↵", esc: "esc", tab: "⇥", up: "↑", down: "↓", left: "←", right: "→", backspace: "⌫" }, Af = (a) => a.split("+").map((f) => zf[f.trim().toLowerCase()] ?? f.trim().toUpperCase());
function Of({ rows: a, at: f }) {
  return /* @__PURE__ */ s.jsx(s.Fragment, { children: a.map(
    (u) => u && /* @__PURE__ */ s.jsx("div", { className: "ss-keys", "data-show": u.show, "data-at": f, "aria-hidden": !0, children: u.caps.map((x, k) => /* @__PURE__ */ s.jsx("kbd", { className: "ss-key", "data-down": u.down, children: x }, k)) }, u.id)
  ) });
}
const _c = { x: 0, y: 0, width: 0, height: 0 }, Cc = (a) => typeof a == "string" ? a : "at" in a ? a.at : null, If = (a, f) => (a == null ? void 0 : a.offsetWidth) && a.getBoundingClientRect().width / a.offsetWidth || f || 1;
function Lo(a, f) {
  const u = a.getBoundingClientRect();
  return { left: u.left, top: u.top, scale: a.offsetWidth && u.width / a.offsetWidth || f || 1, borderX: a.clientLeft, borderY: a.clientTop };
}
function xl(a, f, u, x = Lo(a, u)) {
  const k = f.getBoundingClientRect(), { scale: S } = x;
  return { x: (k.left - x.left) / S - x.borderX, y: (k.top - x.top) / S - x.borderY, width: k.width / S, height: k.height / S };
}
function Df(a, f, u, x = Lo(a, u)) {
  const k = xl(a, f, u, x), S = getComputedStyle(f), L = S.transform, H = L && L !== "none" ? L.match(/^matrix\(([^)]+)\)$/) : null;
  if (!H) return k;
  const [O, ne, G, J, ue, fe] = H[1].split(",").map(Number);
  if (ne || G || ue || fe || !O || !J) return k;
  const I = k.width / O, q = k.height / J, [Z, Ne] = S.transformOrigin.split(" ").map(parseFloat);
  return { x: k.x - Z * (1 - O), y: k.y - Ne * (1 - J), width: I, height: q };
}
const Ff = (a) => {
  const f = getComputedStyle(a);
  return f.transform !== "none" || f.translate && f.translate !== "none" || f.scale && f.scale !== "none" || f.rotate && f.rotate !== "none";
};
function $f(a, f) {
  let u = !0;
  for (let L = f; L && L !== a; L = L.parentElement) if (Ff(L)) {
    u = !1;
    break;
  }
  if (u) return xl(a, f, 1);
  let x = 0, k = 0, S = f;
  for (; S && S !== a; ) {
    x += S.offsetLeft, k += S.offsetTop;
    const L = S.offsetParent;
    if (!L || !a.contains(L)) break;
    S = L, S !== a && (x += S.clientLeft - S.scrollLeft, k += S.clientTop - S.scrollTop);
  }
  return { x, y: k, width: f.offsetWidth, height: f.offsetHeight };
}
function pc(a, f) {
  const u = Object.keys(a);
  return u.length !== Object.keys(f).length ? !1 : u.every((x) => {
    const k = a[x], S = f[x];
    return S && Math.abs(k.x - S.x) < 0.5 && Math.abs(k.y - S.y) < 0.5 && Math.abs(k.width - S.width) < 0.5 && Math.abs(k.height - S.height) < 0.5;
  });
}
function Rc(a) {
  const f = a.parentElement;
  if (!(f != null && f.classList.contains("ss-scroller"))) return;
  const u = a.clientHeight, x = a.scrollHeight, k = x > u ? Math.max(24, u / x * u) : 0, S = x > u ? a.scrollTop / (x - u) * (u - k) : 0;
  f.style.setProperty("--ss-thumb-h", `${k}px`), f.style.setProperty("--ss-thumb-y", `${S}px`);
}
const Uf = {
  /** Moves inside a shot (push-in, pan, a long cursor trip): peak at about 40%, long soft tail. 1.4 to 2.7 s. */
  house: [0.65, 0, 0.1, 1],
  /** The outgoing half of a move that ends in a cut: accelerates into it. */
  through: [0.8, 0, 0.1, 1],
  /** The incoming half after a cut: arrives at speed, settles. 0.6 to 0.8 s (1.6 s for a big pull-out). */
  settle: [0.05, 0.85, 0.3, 1],
  /** A cursor arriving from off-frame, already moving. */
  enter: [0.1, 0.8, 0.3, 0.95],
  /** One long cursor trip across the frame. */
  trip: [0.78, 0, 0.17, 1],
  /** The kit's camera push-in (Camera). */
  camera: [0.45, 0, 0.1, 1]
};
function Bf(a) {
  const [f, u, x, k] = Uf[a], S = 3 * f, L = 3 * (x - f) - S, H = 1 - S - L, O = 3 * u, ne = 3 * (k - u) - O, G = 1 - O - ne, J = (fe) => ((H * fe + L) * fe + S) * fe, ue = (fe) => (3 * H * fe + 2 * L) * fe + S;
  return (fe) => {
    if (fe <= 0) return 0;
    if (fe >= 1) return 1;
    let I = fe;
    for (let q = 0; q < 8; q++) {
      const Z = ue(I);
      if (Math.abs(Z) < 1e-6) break;
      const Ne = I - (J(I) - fe) / Z;
      if (Ne < 0 || Ne > 1) break;
      I = Ne;
    }
    if (Math.abs(J(I) - fe) > 1e-6) {
      let q = 0, Z = 1;
      for (let Ne = 0; Ne < 40; Ne++)
        I = (q + Z) / 2, J(I) < fe ? q = I : Z = I;
    }
    return ((G * I + ne) * I + O) * I;
  };
}
function Mc() {
  try {
    return !1;
  } catch {
    return !0;
  }
}
function zr(a) {
  Mc() && console.warn(`[stageshow] ${a}`);
}
const Lr = (a, f, u) => Math.min(u, Math.max(f, a)), Li = (a) => a < 0.5 ? 4 * a * a * a : 1 - Math.pow(-2 * a + 2, 3) / 2, Wf = (a) => {
  const f = Math.sin(a * 12.9898) * 43758.5453;
  return f - Math.floor(f);
}, hc = (a) => {
  a && window.setTimeout(() => a.removeAttribute("data-touching"), 240);
};
class Tr extends Error {
}
function Hf(a, f) {
  const { rootRef: u, cursorRef: x, pos: k, hovered: S, kindRef: L, keysRef: H, dragging: O, autoUsed: ne, autoRef: G, scaleRef: J, speed: ue, layout: fe, cursor: I, resolve: q, place: Z, remeasure: Ne, ripple: me, setState: Re, setKind: ee, setKeys: V, setLastKeys: ge } = f, $ = Bf("enter"), E = () => {
    if (a.aborted) throw new Tr();
  }, oe = (c, h) => new Promise((y, j) => {
    E();
    const N = () => {
      h(D), a.removeEventListener("abort", N), j(new Tr());
    }, D = c(() => {
      a.removeEventListener("abort", N), a.aborted ? j(new Tr()) : y();
    });
    a.addEventListener("abort", N, { once: !0 });
  }), Y = () => oe((c) => requestAnimationFrame(c), cancelAnimationFrame), pe = (c) => oe((h) => setTimeout(h, c / ue), clearTimeout), Ee = (c) => {
    let h = !0;
    const y = () => {
      h && (h = !1, a.removeEventListener("abort", y), c());
    };
    return a.addEventListener("abort", y, { once: !0 }), y;
  }, ve = async (c, h) => {
    const y = performance.now(), j = c / ue;
    for (; ; ) {
      E();
      const N = Math.min(1, (performance.now() - y) / j);
      if (h(N), N === 1) return;
      await Y();
    }
  }, ce = (c) => {
    const h = [];
    for (let y = c; y && y !== u.current; y = y.parentElement) y.hasAttribute("data-target") && h.push(y);
    return h;
  }, Me = (c) => {
    const h = u.current;
    if (!h) return;
    const y = h.querySelectorAll("[data-cursor]");
    if (!y.length && !ne.current) return;
    y.length && (ne.current = !0);
    const j = h.getBoundingClientRect(), N = j.width / h.offsetWidth || 1, D = h.dataset.cursorBase ?? "pointer";
    let X = D;
    h.setAttribute("data-hit", "");
    const re = document.elementsFromPoint(j.left + c.x * N, j.top + c.y * N);
    h.removeAttribute("data-hit");
    const b = re.find((te) => {
      if (!h.contains(te) || te.closest(".ss-cursor, .ss-keys, .ss-ripple") || getComputedStyle(te).pointerEvents === "none" && !te.closest('[data-cursor], [data-target], button, a[href], [role="button"], [role="menuitem"], [role="option"], [role="tab"]')) return !1;
      let he = 1;
      for (let xe = te; xe && xe !== h.parentElement; xe = xe.parentElement) {
        const ze = getComputedStyle(xe);
        if (ze.visibility === "hidden") return !1;
        he *= Number(ze.opacity);
      }
      return he > 0.15;
    });
    if (b) {
      const te = b.closest('[data-cursor], button, a[href], [role="button"], [role="menuitem"], [role="option"], [role="tab"]');
      X = te && h.contains(te) && te.dataset.cursor ? te.dataset.cursor : D, X !== L.current && ee(X);
      return;
    }
    y.forEach((te) => {
      const he = te.getBoundingClientRect(), xe = (he.left - j.left) / N, ze = (he.top - j.top) / N;
      c.x >= xe && c.x <= xe + he.width / N && c.y >= ze && c.y <= ze + he.height / N && (X = te.dataset.cursor);
    }), X !== L.current && ee(X);
  };
  G.current = Me, O.current || Me(k.current);
  const _e = (c) => {
    if (S.current === c) return;
    const h = ce(c);
    ce(S.current).forEach((y) => h.includes(y) || y.removeAttribute("data-hover")), h.forEach((y) => y.setAttribute("data-hover", "")), S.current = c;
  };
  let se = H.current.id, P = 0;
  const Q = (c) => {
    var y;
    const h = Cc(c);
    return h === null ? null : ((y = u.current) == null ? void 0 : y.querySelector(`[data-target="${h}"]`)) ?? null;
  }, z = {
    get signal() {
      return a;
    },
    put(c) {
      a.aborted || Re((h) => ({ ...h, ...typeof c == "function" ? c(h) : c }));
    },
    async set(c) {
      var h;
      E(), z.put(c), await Y(), await Y(), (h = G.current) == null || h.call(G, k.current), E();
    },
    wait: async (c) => {
      E(), await pe(c);
    },
    rect: (c, h) => {
      const y = u.current, j = y == null ? void 0 : y.querySelector(`[data-target="${c}"]`);
      return !y || !j ? (zr(`no element with data-target="${c}"`), _c) : h != null && h.layout ? $f(y, j) : xl(y, j, J.current);
    },
    center: (c) => q(c),
    caret(c, h) {
      P++;
      const y = Q(c), j = u.current;
      if (!y || !j) return 0;
      const N = j.getBoundingClientRect(), D = N.width / j.offsetWidth || 1, X = N.left + h.x * D, re = N.top + h.y * D, b = [], te = document.createTreeWalker(y, NodeFilter.SHOW_TEXT), he = document.createRange();
      let xe = 0;
      const ze = (Oe) => {
        for (let rt = Oe.parentElement; rt; rt = rt === y ? null : rt.parentElement) {
          const Ie = getComputedStyle(rt);
          if (Ie.opacity === "0" || Ie.visibility === "hidden" || Ie.display === "none") return !0;
        }
        return !1;
      };
      for (let Oe = te.nextNode(); Oe; Oe = te.nextNode()) {
        const rt = Oe.textContent ?? "";
        if (!ze(Oe)) {
          for (let Ie = 0; Ie < rt.length; Ie++) {
            he.setStart(Oe, Ie), he.setEnd(Oe, Ie + 1);
            const ke = he.getBoundingClientRect();
            (ke.width || ke.height) && b.push({ left: ke.left, right: ke.right, mid: (ke.left + ke.right) / 2, top: ke.top, bottom: ke.bottom, at: xe + Ie });
          }
          xe += rt.length;
        }
      }
      if (!b.length || re < b[0].top) return 0;
      if (re > b[b.length - 1].bottom) return xe;
      let Ge = b[0];
      for (const Oe of b) Math.abs((Oe.top + Oe.bottom) / 2 - re) < Math.abs((Ge.top + Ge.bottom) / 2 - re) && (Ge = Oe);
      const Pe = b.filter((Oe) => Math.abs(Oe.top - Ge.top) < (Ge.bottom - Ge.top) / 2), sn = Pe.find((Oe) => Oe.mid > X);
      return sn ? sn.at : Pe[Pe.length - 1].at + 1;
    },
    async move(c, h) {
      E();
      const y = { ...k.current }, j = q(c), N = Math.hypot(j.x - y.x, j.y - y.y);
      if (N < 0.5) return _e(Q(c));
      const D = ce(Q(c));
      _e(ce(S.current).find((xe) => D.includes(xe)) ?? null);
      const X = (h == null ? void 0 : h.duration) ?? Lr(260 + N * 0.9, 300, 650), re = Li, b = Math.min(N * 0.08, 24), te = -(j.y - y.y) / N, he = (j.x - y.x) / N;
      await ve(X, (xe) => {
        const ze = re(xe), Ge = Math.sin(Math.PI * ze) * b, Pe = h != null && h.path ? h.path(ze, y, j) : { x: y.x + (j.x - y.x) * ze + te * Ge, y: y.y + (j.y - y.y) * ze + he * Ge };
        Z(Pe), Me(Pe), h != null && h.onMove && fc.flushSync(() => h.onMove(Pe, y, xe));
      }), E(), _e(Q(c));
    },
    async click(c, h) {
      E(), c !== void 0 && (await z.move(c), await pe(120)), E();
      const y = c !== void 0 ? Q(c) : S.current, j = x.current, N = (I == null ? void 0 : I.style) === "touch", D = Ee(() => {
        j == null || j.removeAttribute("data-pressed"), y == null || y.removeAttribute("data-pressed"), N && hc(j);
      });
      try {
        N && (j == null || j.setAttribute("data-touching", ""), await pe(140), E());
        for (let X = 0; X < (h != null && h.double ? 2 : 1); X++)
          X && await pe(70), E(), j == null || j.setAttribute("data-pressed", "true"), I != null && I.ripple && me(k.current), y == null || y.setAttribute("data-pressed", h != null && h.right ? "right" : ""), await pe(h != null && h.double ? 80 : 100), E(), j == null || j.removeAttribute("data-pressed"), y == null || y.removeAttribute("data-pressed");
      } finally {
        D();
      }
    },
    async scroll(c, h, y) {
      var b, te;
      E();
      const j = Q(c);
      if (!j) return;
      const N = j.scrollTop;
      let D = typeof h == "number" ? h : N;
      if (typeof h == "string") {
        const he = Q(h);
        he && (D = N + (he.getBoundingClientRect().top - j.getBoundingClientRect().top) / If(u.current, J.current) - ((y == null ? void 0 : y.offset) ?? 0));
      }
      if (D = Lr(D, 0, j.scrollHeight - j.clientHeight), I) {
        const he = xl(u.current, j, J.current || 1), xe = k.current;
        xe.x >= he.x + 8 && xe.x <= he.x + he.width - 8 && xe.y >= he.y + 8 && xe.y <= he.y + he.height - 8 || (await this.move({ x: he.x + he.width * 0.6, y: he.y + he.height * 0.55 }), await this.wait(120));
      }
      const X = (b = j.parentElement) != null && b.classList.contains("ss-scroller") ? j.parentElement : null;
      X == null || X.setAttribute("data-scrolling", "");
      const re = Ee(() => X == null ? void 0 : X.removeAttribute("data-scrolling"));
      try {
        await ve((y == null ? void 0 : y.duration) ?? Lr(420 + Math.abs(D - N) * 1.2, 500, 1400), (he) => {
          j.scrollTop = N + (D - N) * Li(he), j.toggleAttribute("data-scrolled", j.scrollTop > 0.5), Rc(j);
        }), E();
      } finally {
        re();
      }
      Ne(), (te = G.current) == null || te.call(G, k.current);
    },
    async snap(c, h) {
      var N;
      E();
      const y = h ? (N = u.current) == null ? void 0 : N.querySelector(`[data-target="${h}"]`) : u.current;
      y == null || y.setAttribute("data-instant", "");
      const j = Ee(() => y == null ? void 0 : y.removeAttribute("data-instant"));
      try {
        z.put(c), await Y(), await Y(), E();
      } finally {
        j();
      }
    },
    async key(c) {
      E();
      const h = Af(c), y = ++se, j = H.current;
      ge(j.caps.length ? { ...j, show: !1, down: !1 } : null), V({ id: y, caps: h, show: !1, down: !1 }), await Y(), await Y(), E(), V({ id: y, caps: h, show: !0, down: !1 }), await pe(180), E(), V({ id: y, caps: h, show: !0, down: !0 }), await pe(140), E(), V({ id: y, caps: h, show: !0, down: !1 }), pe(600).then(() => {
        se === y && !a.aborted && V({ id: y, caps: h, show: !1, down: !1 });
      }, (N) => {
        N instanceof Tr || console.error("[stageshow] script error", N);
      });
    },
    async stagger(c, h, y = 60) {
      await Promise.all(
        c.map(async (j, N) => {
          N && await pe(y * N), E(), await h(j, N);
        })
      );
    },
    mark(c) {
      var h;
      a.aborted || (h = u.current) == null || h.setAttribute("data-mark", c);
    },
    async cursor(c) {
      E(), ee(c), await Y();
    },
    async type(c, h, y) {
      const j = (y == null ? void 0 : y.interval) ?? 35;
      for (let N = 0; N <= h.length; N++)
        E(), Re((D) => ({ ...D, [c]: h.slice(0, N) })), await pe(j * (0.7 + 0.6 * Wf(N)));
    },
    place(c) {
      var y;
      if (a.aborted) return;
      const h = q(c);
      Z(h), (y = G.current) == null || y.call(G, h);
    },
    async enter(c, h) {
      E();
      const y = q(c), j = u.current, N = { x: 0, y: 0, w: j.offsetWidth, h: j.offsetHeight }, D = 40, X = [y.x - N.x, N.x + N.w - y.x, y.y - N.y, N.y + N.h - y.y], re = X.indexOf(Math.min(...X)), b = re === 0 ? { x: N.x - D, y: y.y + N.h * 0.12 } : re === 1 ? { x: N.x + N.w + D * 0.4, y: y.y + N.h * 0.12 } : re === 2 ? { x: y.x - N.w * 0.06, y: N.y - D } : { x: y.x + N.w * 0.06, y: N.y + N.h + D * 0.4 };
      Z(b), _e(null), await ve((h == null ? void 0 : h.duration) ?? 700, (te) => {
        const he = $(te), xe = { x: b.x + (y.x - b.x) * he, y: b.y + (y.y - b.y) * he };
        Z(xe), Me(xe);
      }), E(), _e(Q(c));
    },
    async drag(c, h, y) {
      var Oe, rt, Ie;
      E();
      const j = { ...k.current }, N = q(c), D = Math.hypot(N.x - j.x, N.y - j.y);
      _e(null);
      const X = L.current, re = X === "ibeam" || X === "crosshair", b = !re && (y == null ? void 0 : y.cursor) !== "preserve", te = (I == null ? void 0 : I.style) === "touch", he = (ke) => {
        const _t = 1.1428571428571428;
        return ke < 0.25 ? ke * ke / (2 * 0.25) * _t : (ke - 0.25 / 2) * _t;
      };
      te && ((Oe = x.current) == null || Oe.setAttribute("data-touching", ""), await pe(140), E());
      const xe = te ? ((rt = x.current) == null ? void 0 : rt.querySelector(".ss-cursor__streak")) ?? null : null, ze = [], Ge = (ke) => {
        ze.unshift({ ...ke }), ze.length > 9 && ze.pop();
        const mt = ze[ze.length - 1], _t = ke.x - mt.x, $t = ke.y - mt.y, Ut = Math.min(Math.hypot(_t, $t), 100);
        xe && (xe.style.width = `${Ut}px`, xe.style.left = `${-Ut}px`, xe.style.transform = `rotate(${Math.atan2($t, _t)}rad)`);
      };
      O.current = !0;
      const Pe = x.current, sn = Ee(() => {
        O.current = !1, Pe == null || Pe.removeAttribute("data-pressed"), Pe == null || Pe.removeAttribute("data-swiping"), te && hc(Pe);
      });
      try {
        Pe == null || Pe.setAttribute("data-pressed", "true"), await pe(te ? 170 : 60), te && (xe && (xe.style.width = "0px"), Pe == null || Pe.setAttribute("data-swiping", "")), E(), b && !te && ee("grab"), te || await pe(70), E(), Pe == null || Pe.removeAttribute("data-pressed");
        const ke = re ? 0 : Math.min(D * 0.06, 18), mt = D ? -(N.y - j.y) / D : 0, _t = D ? (N.x - j.x) / D : 0, $t = re && Math.abs(N.y - j.y) > 6;
        $t && N.y > j.y && N.x < j.x - 2 && zr("a text selection that ends left of where it starts overshoots and shrinks back; select text that starts a line, or fits on one");
        const Ut = P;
        await ve(te ? (y == null ? void 0 : y.duration) ?? Lr(180 + D * 0.5, 240, 300) : (y == null ? void 0 : y.duration) ?? Lr(360 + D * 1.1, 450, 900), (on) => {
          var qt;
          const vt = te ? he(on) : Li(on), an = Math.sin(Math.PI * vt) * ke, Zt = $t ? 1 - (1 - vt) * (1 - vt) : vt, kn = $t ? vt * vt : vt, lt = ((qt = y == null ? void 0 : y.path) == null ? void 0 : qt.call(y, vt, j, N)) ?? { x: j.x + (N.x - j.x) * kn + mt * an, y: j.y + (N.y - j.y) * Zt + _t * an };
          fc.flushSync(() => h == null ? void 0 : h(lt, j, on)), Z(lt), te && Ge(lt);
        }), re && h && P === Ut && zr("selection drift: a text selection drag never read a.caret(), so the highlight is not under the I-beam; set it from a.caret(name, at) in onMove"), E(), b && !te && ee(X === "grab" ? "pointer" : X);
      } finally {
        sn();
      }
      (Ie = G.current) == null || Ie.call(G, N);
    },
    layout: fe
  };
  for (const c of Object.keys(z)) {
    const h = z[c];
    typeof h == "function" && (z[c] = (...y) => {
      const j = h.apply(z, y);
      return j instanceof Promise && j.catch((N) => {
        N instanceof Tr || console.error("[stageshow] script error", N);
      }), j;
    });
  }
  return z;
}
function Vf(a, f, u, x) {
  const k = Object.keys(f).filter(
    (S) => JSON.stringify(a[S]) !== JSON.stringify(f[S])
  );
  k.length && zr(`loop seam: state still differs from initial at the end of the script (${k.join(", ")})`), x && Math.hypot(u.x - x.x, u.y - x.y) > 1 && zr("loop seam: cursor does not end where it starts");
}
function Qf() {
  return /* @__PURE__ */ s.jsx("svg", { height: "24", width: "24", viewBox: "0 0 32 32", fill: "none", children: /* @__PURE__ */ s.jsxs("g", { transform: "translate(10 7)", children: [
    /* @__PURE__ */ s.jsx("path", { d: "m6.148 18.473 1.863-1.003 1.615-.839-2.568-4.816h4.332l-11.379-11.408v16.015l3.316-3.221z", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("path", { d: "m6.431 17 1.765-.941-2.775-5.202h3.604l-8.025-8.043v11.188l2.53-2.442z", fill: "#000" })
  ] }) });
}
function Kf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "10", height: "16", viewBox: "0 0 10 16", fill: "none", overflow: "visible", children: [
    /* @__PURE__ */ s.jsx("path", { d: "M3 1H7M3 15H7M5 1V15", style: { stroke: "var(--ss-cursor-edge, #fff)" }, strokeWidth: "2.6", strokeLinecap: "round" }),
    /* @__PURE__ */ s.jsx("path", { d: "M3 1H7M3 15H7M5 1V15", style: { stroke: "var(--ss-cursor-line, #000)" }, strokeWidth: "1", strokeLinecap: "round" })
  ] });
}
function Yf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "17", height: "17", viewBox: "0 0 17 17", fill: "none", overflow: "visible", children: [
    /* @__PURE__ */ s.jsx("path", { d: "M8.5 0V17M0 8.5H17", style: { stroke: "var(--ss-cursor-edge, #fff)" }, strokeWidth: "2.6" }),
    /* @__PURE__ */ s.jsx("path", { d: "M8.5 0V17M0 8.5H17", style: { stroke: "var(--ss-cursor-line, #000)" }, strokeWidth: "1" })
  ] });
}
function Xf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "26", height: "26", viewBox: "0 0 32 32", fill: "none", children: [
    /* @__PURE__ */ s.jsx(
      "path",
      {
        d: "M10.6 6a1.7 1.7 0 0 1 3.4 0v6.6a1.3 1.3 0 0 1 2.6 0v.7a1.3 1.3 0 0 1 2.6 0v.7a1.3 1.3 0 0 1 2.6 0V19c0 3.1-2 5.6-5 5.6h-2.6c-2 0-3.3-.9-4.4-2.4l-3.1-4.1c-.6-.9-.4-2 .5-2.5.8-.4 1.7-.2 2.3.5l1.1 1.4V6Z",
        fill: "#fff",
        stroke: "#000",
        strokeWidth: "1.1",
        strokeLinejoin: "round"
      }
    ),
    /* @__PURE__ */ s.jsx("path", { d: "M14 12.6v3.6M16.6 13.3v3M19.2 14v2.6", stroke: "#000", strokeWidth: "1", strokeLinecap: "round" })
  ] });
}
function Gf() {
  return /* @__PURE__ */ s.jsx("svg", { width: "26", height: "26", viewBox: "0 0 32 32", fill: "none", children: /* @__PURE__ */ s.jsxs("g", { transform: "translate(7 6)", children: [
    /* @__PURE__ */ s.jsx("path", { d: "m4.5557 8.5742c-.098-.375-.196-.847-.406-1.552-.167-.557-.342-.859-.47-1.233-.155-.455-.303-.721-.496-1.181-.139-.329-.364-1.048-.457-1.44-.119-.509.033-.924.244-1.206.253-.339.962-.49 1.357-.351.371.13.744.512.916.788.288.46.357.632.717 1.542.393.992.564 1.918.611 2.231l.085.452c-.001-.04-.043-1.122-.044-1.162-.035-1.029-.06-1.823-.038-2.939.002-.126.064-.587.084-.715.078-.5.305-.8.673-.979.412-.201.926-.215 1.401-.017.423.173.626.55.687 1.022.014.109.094.987.093 1.107-.013 1.025.006 1.641.015 2.174.004.231.003 1.625.017 1.469.061-.656.094-3.189.344-3.942.144-.433.405-.746.794-.929.431-.203 1.113-.07 1.404.243.285.305.446.692.482 1.153.032.405-.019.897-.02 1.245 0 .867-.021 1.324-.037 2.121-.001.038-.015.298.023.182.094-.28.188-.542.266-.745.049-.125.241-.614.359-.859.114-.234.211-.369.415-.688.2-.313.415-.448.668-.561.54-.235 1.109.112 1.301.591.086.215.009.713-.028 1.105-.061.647-.254 1.306-.352 1.648-.128.447-.274 1.235-.34 1.601-.072.394-.234 1.382-.359 1.82-.086.301-.371.978-.652 1.384 0 0-1.074 1.25-1.192 1.812-.117.563-.078.567-.101.965-.024.399.121.923.121.923s-.802.104-1.234.034c-.391-.062-.875-.841-1-1.078-.172-.328-.539-.265-.682-.023-.225.383-.709 1.07-1.051 1.113-.668.084-2.054.03-3.139.02 0 0 .185-1.011-.227-1.358-.305-.26-.83-.784-1.144-1.06l-.832-.921c-.284-.36-.629-1.093-1.243-1.985-.348-.504-1.027-1.085-1.284-1.579-.223-.425-.331-.954-.19-1.325.225-.594.675-.897 1.362-.832.519.05.848.206 1.238.537.225.19.573.534.75.748.163.195.203.276.377.509.23.307.302.459.214.121", fill: "#fff" }),
    /* @__PURE__ */ s.jsxs("g", { stroke: "#000", strokeLinecap: "round", strokeWidth: ".75", children: [
      /* @__PURE__ */ s.jsx("path", { d: "m4.5557 8.5742c-.098-.375-.196-.847-.406-1.552-.167-.557-.342-.859-.47-1.233-.155-.455-.303-.721-.496-1.181-.139-.329-.364-1.048-.457-1.44-.119-.509.033-.924.244-1.206.253-.339.962-.49 1.357-.351.371.13.744.512.916.788.288.46.357.632.717 1.542.393.992.564 1.918.611 2.231l.085.452c-.001-.04-.043-1.122-.044-1.162-.035-1.029-.06-1.823-.038-2.939.002-.126.064-.587.084-.715.078-.5.305-.8.673-.979.412-.201.926-.215 1.401-.017.423.173.626.55.687 1.022.014.109.094.987.093 1.107-.013 1.025.006 1.641.015 2.174.004.231.003 1.625.017 1.469.061-.656.094-3.189.344-3.942.144-.433.405-.746.794-.929.431-.203 1.113-.07 1.404.243.285.305.446.692.482 1.153.032.405-.019.897-.02 1.245 0 .867-.021 1.324-.037 2.121-.001.038-.015.298.023.182.094-.28.188-.542.266-.745.049-.125.241-.614.359-.859.114-.234.211-.369.415-.688.2-.313.415-.448.668-.561.54-.235 1.109.112 1.301.591.086.215.009.713-.028 1.105-.061.647-.254 1.306-.352 1.648-.128.447-.274 1.235-.34 1.601-.072.394-.234 1.382-.359 1.82-.086.301-.371.978-.652 1.384 0 0-1.074 1.25-1.192 1.812-.117.563-.078.567-.101.965-.024.399.121.923.121.923s-.802.104-1.234.034c-.391-.062-.875-.841-1-1.078-.172-.328-.539-.265-.682-.023-.225.383-.709 1.07-1.051 1.113-.668.084-2.054.03-3.139.02 0 0 .185-1.011-.227-1.358-.305-.26-.83-.784-1.144-1.06l-.832-.921c-.284-.36-.629-1.093-1.243-1.985-.348-.504-1.027-1.085-1.284-1.579-.223-.425-.331-.954-.19-1.325.225-.594.675-.897 1.362-.832.519.05.848.206 1.238.537.225.19.573.534.75.748.163.195.203.276.377.509.23.307.302.459.214.121", strokeLinejoin: "round" }),
      /* @__PURE__ */ s.jsx("path", { d: "m11.566 12.734v-3.459" }),
      /* @__PURE__ */ s.jsx("path", { d: "m9.551 12.746-.016-3.473" }),
      /* @__PURE__ */ s.jsx("path", { d: "m7.555 9.305.021 3.426" })
    ] })
  ] }) });
}
function Zf() {
  return /* @__PURE__ */ s.jsx("svg", { width: "30", height: "30", viewBox: "0 0 32 32", fill: "none", children: /* @__PURE__ */ s.jsxs("g", { transform: "translate(8 9)", children: [
    /* @__PURE__ */ s.jsx("path", { d: "m3.44281398 1.68449726c-.74326136.27630142-1.05584685.8131257-1.07636853 1.38003696-.01344897.37336893.06665513.72649286.23114214 1.18694303-.02596219-.07267623.09676488.29282004.12116236.37362273.05052942.16918921-.4865367-.05865774-.81377307.00741883-.36363321.07113868-.84783757.38332307-1.10006887.79754775-.29643467.48542737-.3109609 1.04368567-.08235979 2.04824266.12491868.54736183.36572145 1.00836814.71076689 1.44594879.15329951.1944118.5713628.64726015.60307236.6875974l.84854343.94062339c.15080214.1358526.25794954.2361946.57590427.5380259.3147558.2987762.4647038.4380078.60308951.555976.05846214.0492474.10784267.1797116.12740685.3736249.01609788.1595565.01049553.3375341-.0090192.5090254-.00674888.0593077-.01325791.1020883-.01698742.1224696-.04189161.228932.13269563.4403386.36541902.4424835.21585671.0019894.38528595.0046546.82216479.0123538.09483476.0016698.09483476.0016698.18993053.0033129 1.16876447.0200186 1.75308289.0147904 2.17807912-.0385723.45429894-.0572869.92650915-.6110188 1.32698393-1.2957591.34289141.6108338.81859723 1.2057867 1.2995685 1.2820532.1510118.0244148.3353555.0322555.548787.0275887.1606725-.0035131.3307029-.0140241.5021961-.0293376.1276907-.0114022.2293359-.0228648.29003-.0307451.2258836-.0293282.373669-.251611.3133108-.4712481-.0130351-.0474332-.0339838-.1345011-.0551094-.2441635-.0245945-.1276687-.0423383-.2523857-.0503381-.365988-.0050217-.0713101-.0059948-.1359317-.0027687-.1918983.0059157-.0980798.0077938-.1530073.0108033-.281125.0010795-.0448938.0010795-.0448938.0024606-.0845172.0054208-.1364475.0233824-.2649146.0815132-.544638.0250088-.1201275.1473169-.352189.3398902-.639435.0571394-.0852302.1195783-.1742239.1864664-.26609712.1272143-.17473362.2641361-.35131772.4011075-.52030772.082051-.10123129.145482-.17695689.1808122-.21807676.2967593-.42378347.612817-1.11823437.7291396-1.52536348.1117407-.39153936.202351-1.12501196.254373-1.81690429.029923-.39968605.0410555-.72381216.0410555-1.23011613.0000742-.09758414.0000742-.09758414.0002975-.17670236.0003569-.11115478.0003569-.11115478.000115-.20711835-.0008934-.15683883-.0055282-.31323355-.0207085-.69507578-.0313109-.81293139-.4771727-1.33911388-1.1344906-1.44058831-.559108-.08631314-1.0586051.08188477-1.2779293.31625977-.0755526.08073733.0036753-.2781823-.2159489-.62316278-.1644465-.25841586-.593184-.58905957-.9209287-.65355552-.335487-.06535532-.73539548-.05811715-1.1017193.00667481-.32093157.05742909-.68608434.33741751-.87176225.64688068-.12411885.20686477.03884667-.00592296-.09368743-.23401341-.18231052-.31422641-.60754287-.59486422-1.01411454-.67799709-.34643562-.07139428-.74182572-.04452925-1.09945614.0633873-.43336319.1291117-1.01795827.61460976-.94899189 1.15552627-.34375-.54091651-1.25026717-.691379-1.97906097-.42111797z", fill: "#000" }),
    /* @__PURE__ */ s.jsx("path", { d: "m7.31951013 1.62138197c.20710357.04234751.44724204.20083012.51632974.31990811.08404358.1446387.15562749.36413806.21048667.6366124.02933373.14569467.12179446 1.2125285.29383112 1.32370243.41279229.04533731.41279229.04533731.52658055-.12364345.03545705-.07383858.03545705-.07383858.04226523-.1029106.01416796-.06009544.02463332-.12677987.0351322-.21754028l.00854738-.07915386.00047673-.00942804.00327525-.03167185c.01085148-.11424313.04184125-.4312127.05388392-.53034902.03788792-.31189663.08766449-.52757784.13944093-.6138719.0713024-.11883734.31942298-.28274442.43149612-.30279961.2804398-.04960082.58940103-.05519288.82623993-.00905543.1084394.02134018.3709471.22378689.432331.32024744.1291079.20279957.2524316.84889766.3225486 1.4970065-.0102194.04624251-.0102194.04624251.1640069.28984194.5843296-.06677889.5843296-.06677889.5703629-.17490247.0159511-.03856429.0284824-.08294031.045969-.15118961.0423876-.16089067.0697594-.25204451.111066-.35549917.0288558-.07227096.0592914-.13391873.0904889-.18278042.1209187-.19031132.4335712-.319392.7077174-.27707028.2943447.04543991.4816904.26653537.4994912.72869815.0148821.37434892.0193146.5239164.0201469.6700184l-.0004247.37954865c0 .48831141-.0104951.79388164-.0389535 1.17400348-.0480918.63962116-.1348512 1.34192123-.227649 1.66708484-.0946325.33121345-.3766371.95084197-.6003915 1.27298482-.0161892.01580846-.0841508.09694273-.1710333.20413492-.1445842.17838247-.2892181.36491271-.4247891.5511244-.0723398.09936149-.1402862.19620479-.2030964.2898938-.2440054.36396314-.400553.66098894-.4512157.90434304-.0659304.3172546-.0893838.4850003-.0966379.6675968-.0017072.0490782-.0017072.0490782-.002845.096677-.0028064.119476-.004437.1671639-.0097087.2545848-.0052654.091322-.0038193.187354.00332.2887353.0103318.1467182.1058713.3478531.1058713.3478531s-.2321503-.0119819-.3742084-.0088758c-.1718098.0037567-.3147843-.0023244-.4138162-.0183342-.1440353-.0228411-.53014068-.5057331-.7278511-.8821737-.30227042-.5764228-1.03604858-.5484427-1.33684295-.0394061-.26854779.4591613-.65918083.9172326-.7740684.9317199-.37404082.0469647-.94643778.0520862-2.07160079.0328144-.09480875-.0016381-.46003446-.0128683-.64600494-.0157445-.18597048-.0028763.05008807-.1790283.02786486-.399297-.03726222-.36933-.15125405-.6704984-.38877094-.8705429-.12241569-.1043631-.26774964-.2393104-.56509654-.5215613-.33323493-.3163366-.44236499-.4185353-.57290215-.533275l-.80130455-.89071892c-.03955779-.05174211-.45812831-.5051399-.5872217-.6688539-.28069963-.35597842-.47062947-.71959073-.56844755-1.14820437-.18921973-.83150113-.1793328-1.21146622-.00855589-1.49112273.13743587-.2257023.43815377-.4195862.60596039-.45241793.17165981-.03465512.55153059-.01648617.62179422.02229321.09902279.05401056.13357243.07300285.16379074.09097645.03572494.02124891.05965747.03799198.08182912.05708809.03426437.02951139.07235014.07170412.12420211.14044502.03611591.04821025.07806642.1053997.1423779.19304882.06054643.0816627.09183576.12069421.13369221.1590035.28038907.25662728.68391532.03238058.65052057-.32606956-.00567036-.06086415-.02203766-.12694598-.05458621-.23708502-.04356824-.15021272.00433013-.05284275-.26002629-.56642281-.08720664-.16942124-.13955864-.28835362-.17428227-.4046158l-.03412852-.10219113c-.03838756-.11059767-.09558223-.26854489-.12612861-.35199347l-.02009957-.05467087.002.008-.05974804-.17751191c-.09232236-.28807194-.13413567-.51358087-.12645475-.72681781.01040781-.28751553.16037753-.54506871.58790983-.70400047.40142488-.1488616 1.07786076.00117106 1.20581167.27856864.04319814.09369738.08927466.21199471.13900415.35457792l.03930997.11680217c.05539717.16759437.13470873.41493582.13860471.42816881.02724222.08344874.0471839.13860719.06943813.18441246.00217869.06301886.00217869.06301886.35429398.23177937.41699479-.29154152.41699479-.29154152.38019201-.37525838.00571063-.08773482.00758408-.17356287.00965287-.37317647.00242546-.23402898.00423842-.33154773.00994479-.45966208.01316411-.29554918.0437926-.51142116.09291227-.63864415.09160418-.23801371.25279279-.40993649.4432431-.46667832.24458613-.07380253.51465245-.09215236.73323569-.04710649zm1.21356228 4.27672201c-.20710459.00095412-.37422255.16961903-.37326843.37672361l.016 3.473c.00095412.20710459.16961903.37422251.37672361.37326841.20710459-.0009541.37422255-.16961901.37326843-.37672359l-.016-3.473c-.00095412-.20710459-.16961903-.37422255-.37672361-.37326843zm2.03332759.00229602c-.2071068 0-.375.16789322-.375.375v3.459c0 .20710678.1678932.375.375.375s.375-.16789322.375-.375v-3.459c0-.20710678-.1678932-.375-.375-.375zm-4.01399856.02930704c-.20710289.00126946-.37396385.17018863-.3726944.37729152l.021 3.426c.00126946.20710289.17018863.37396384.37729152.37269444.20710289-.0012695.37396385-.17018867.3726944-.37729156l-.021-3.426c-.00126946-.20710289-.17018863-.37396385-.37729152-.3726944z", fill: "#fff" })
  ] }) });
}
function qf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "16", height: "16", viewBox: "0 0 20 20", fill: "none", xmlns: "http://www.w3.org/2000/svg", children: [
    /* @__PURE__ */ s.jsx("circle", { cx: "10", cy: "10", r: "8", stroke: "rgba(0,0,0,0.15)", strokeWidth: "2" }),
    /* @__PURE__ */ s.jsx("path", { d: "M10 2A8 8 0 0 1 18 10", stroke: "black", strokeWidth: "2", strokeLinecap: "round" })
  ] });
}
const mc = "M0-8.4 2.55-3.65H-2.55ZM0 8.4 2.55 3.65H-2.55Z";
function zi({ turn: a }) {
  return /* @__PURE__ */ s.jsx("svg", { width: "21", height: "21", viewBox: "-14 -14 28 28", overflow: "visible", children: /* @__PURE__ */ s.jsxs("g", { transform: `rotate(${a})`, strokeLinejoin: "round", children: [
    /* @__PURE__ */ s.jsx("path", { d: mc, style: { fill: "var(--ss-cursor-edge, #fff)", stroke: "var(--ss-cursor-edge, #fff)" }, strokeWidth: "3.2" }),
    /* @__PURE__ */ s.jsx("path", { d: mc, style: { fill: "var(--ss-cursor-line, #000)", stroke: "var(--ss-cursor-line, #000)" }, strokeWidth: "1.2" })
  ] }) });
}
const Jf = () => /* @__PURE__ */ s.jsx(zi, { turn: 0 }), bf = () => /* @__PURE__ */ s.jsx(zi, { turn: 90 }), e0 = () => /* @__PURE__ */ s.jsx(zi, { turn: -45 }), t0 = () => /* @__PURE__ */ s.jsx(zi, { turn: 45 }), vc = {
  pointer: Qf,
  ibeam: Kf,
  crosshair: Yf,
  hand: Xf,
  open: Gf,
  grab: Zf,
  wait: qf,
  "resize-ns": Jf,
  "resize-ew": bf,
  "resize-nwse": e0,
  "resize-nesw": t0
}, n0 = {
  pointer: { x: 7.5, y: 5.25 },
  ibeam: { x: 5, y: 8 },
  crosshair: { x: 8.5, y: 8.5 },
  hand: { x: 9.75, y: 3.25 },
  open: { x: 11.7, y: 10.4 },
  grab: { x: 12, y: 12 },
  wait: { x: 8, y: 8 },
  "resize-ns": { x: 10.5, y: 10.5 },
  "resize-ew": { x: 10.5, y: 10.5 },
  "resize-nwse": { x: 10.5, y: 10.5 },
  "resize-nesw": { x: 10.5, y: 10.5 }
}, r0 = { x: 4, y: 3 };
function l0() {
  return /* @__PURE__ */ s.jsx("svg", { width: "22", height: "22", viewBox: "0 0 22 22", className: "ss-cursor__arrow", "aria-hidden": !0, children: /* @__PURE__ */ s.jsx("path", { d: "M4 3 18.5 9.6 11.8 11.8 9.6 18.5Z" }) });
}
function i0({ cursorRef: a, style: f = "real", kind: u }) {
  return /* @__PURE__ */ s.jsxs("div", { ref: a, className: "ss-cursor", "data-style": f, "data-kind": u, "aria-hidden": !0, children: [
    f === "touch" && /* @__PURE__ */ s.jsx("span", { className: "ss-cursor__streak" }),
    /* @__PURE__ */ s.jsxs("div", { className: "ss-cursor__press", children: [
      (f === "circle" || f === "touch") && /* @__PURE__ */ s.jsx("span", { className: "ss-cursor__dot" }),
      f !== "circle" && f !== "touch" && Object.keys(vc).map((x) => {
        const k = f === "arrow";
        if (k && x !== "pointer" && x !== "ibeam") return null;
        const S = k && x === "pointer" ? l0 : vc[x], L = k && x === "pointer" ? r0 : n0[x], H = k && u !== "ibeam" ? "pointer" : u;
        return /* @__PURE__ */ s.jsx(
          "div",
          {
            className: "ss-cursor__glyph",
            "data-glyph": x,
            "data-active": x === H,
            style: { marginLeft: -L.x, marginTop: -L.y, transformOrigin: `${L.x}px ${L.y}px` },
            children: /* @__PURE__ */ s.jsx(S, {})
          },
          x
        );
      })
    ] })
  ] });
}
function s0(a, f) {
  const u = document.createElement("span");
  u.className = "ss-ripple", u.style.left = `${f.x}px`, u.style.top = `${f.y}px`, a.appendChild(u), u.addEventListener("animationend", () => u.remove());
}
const Pc = T.createContext({
  theme: "light",
  palette: "accent",
  fidelity: "standard",
  layout: "wide"
}), o0 = () => T.useContext(Pc), Lc = T.createContext(!1);
function Ai() {
  const a = T.useContext(Lc), [f, u] = T.useState(!1);
  return T.useEffect(() => {
    const x = window.matchMedia("(prefers-reduced-motion: reduce)"), k = () => u(x.matches);
    return k(), x.addEventListener("change", k), () => x.removeEventListener("change", k);
  }, []), a || f;
}
const rr = {
  now: () => performance.now(),
  raf: (a) => requestAnimationFrame(a),
  cancelRaf: (a) => cancelAnimationFrame(a),
  // Layout must finish even when a preview is paused. Keep these callbacks
  // separate: running arbitrary motion RAFs at a frozen timestamp can still
  // advance a spring that integrates once per callback.
  layoutRaf: (a) => {
    var f;
    return ((f = rr.recording) == null ? void 0 : f.requestLayoutFrame(a)) ?? requestAnimationFrame(a);
  },
  cancelLayoutRaf: (a) => {
    const f = rr.recording;
    f ? f.cancelLayoutFrame(a) : cancelAnimationFrame(a);
  },
  timeout: (a, f) => window.setTimeout(a, f),
  clearTimeout: (a) => window.clearTimeout(a),
  /** The recorder's control while one drives the page, else null. */
  get recording() {
    var a;
    return typeof window > "u" ? null : ((a = window.__stageshow) == null ? void 0 : a.clock) ?? null;
  }
}, a0 = {};
function Ft({
  width: a,
  height: f,
  initial: u = a0,
  script: x,
  poster: k,
  cursor: S,
  hover: L,
  play: H = "loop",
  compact: O,
  keys: ne = "bottom",
  palette: G = "accent",
  greys: J,
  fidelity: ue = "standard",
  specimen: fe,
  unframed: I,
  speed: q = 1,
  accent: Z,
  tokens: Ne,
  ground: me,
  fill: Re = !1,
  theme: ee = "light",
  className: V,
  children: ge
}) {
  const $ = H === "hover" && typeof window < "u" && window.matchMedia("(hover: none)").matches ? "once" : H, [E, oe] = T.useState("wide"), Y = T.useRef(E);
  Y.current = E;
  const pe = () => {
    const A = S.at;
    return typeof A == "object" && "wide" in A ? A[Y.current] : A;
  }, [Ee, ve] = T.useState(!1), ce = E === "compact" && O ? O.width : a, Me = E === "compact" && O ? O.height : f, _e = T.useRef(null), se = T.useRef(null), P = T.useRef(null), Q = Ai(), z = !x || Q, [c, h] = T.useState(() => z && k ? k : u), y = T.useRef(c);
  y.current = c;
  const [j, N] = T.useState(1), D = T.useRef(1);
  D.current = j;
  const X = typeof window > "u" ? {} : window.__stageshow ?? {}, re = q / (X.slow ?? 1), b = X.theme ?? ee, [te, he] = T.useState((S == null ? void 0 : S.kind) ?? "pointer"), xe = (A) => {
    const ye = se.current;
    !ye || Q || s0(ye, A);
  }, ze = T.useRef(te);
  ze.current = te;
  const [Ge, Pe] = T.useState({ id: 0, caps: [], show: !1, down: !1 }), [sn, Oe] = T.useState(null), rt = T.useRef(Ge);
  rt.current = Ge;
  const Ie = T.useRef({ x: 0, y: 0 }), ke = T.useRef(null), [mt, _t] = T.useState(0), $t = T.useRef(!1), Ut = T.useRef(!1), on = T.useRef(null);
  T.useLayoutEffect(() => {
    const A = _e.current;
    if (!A) return;
    const ye = () => {
      var bt, Sn;
      const Ae = A.clientWidth, it = !!((bt = A.parentElement) != null && bt.closest("[data-ss-wide]")), Ct = O && !it && Ae < O.below ? "compact" : "wide";
      oe(Ct);
      const ft = Re || !!((Sn = A.parentElement) != null && Sn.closest("[data-ss-fill]"));
      ve(ft);
      const Se = Ct === "compact" ? O.width : a, Je = Math.min(ft ? 2 : 1, Ae / Se);
      N(Je), _t(Math.max(0, (Ae - Se * Je) / 2));
    };
    ye();
    const de = new ResizeObserver(ye);
    de.observe(A);
    const Ue = new MutationObserver(ye);
    for (let Ae = A.parentElement; Ae; Ae = Ae.parentElement)
      Ue.observe(Ae, { attributes: !0, attributeFilter: ["data-ss-wide", "data-ss-fill"] });
    return () => {
      de.disconnect(), Ue.disconnect();
    };
  }, [a, O == null ? void 0 : O.below, O == null ? void 0 : O.width, Re]);
  const [vt, an] = T.useState({}), Zt = T.useCallback(() => {
    const A = se.current;
    if (!A) return {};
    const ye = {}, de = A.querySelectorAll("[data-target]");
    if (!de.length) return ye;
    const Ue = Lo(A, D.current);
    return de.forEach((Ae) => {
      ye[Ae.dataset.target] = Df(A, Ae, D.current, Ue);
    }), ye;
  }, []), kn = T.useRef({ n: 0, frame: 0, owed: !1 }), lt = T.useCallback(() => {
    const A = kn.current;
    if (A.frame || (A.frame = rr.layoutRaf(() => {
      if (A.n = 0, A.frame = 0, !A.owed) return;
      A.owed = !1;
      const de = Zt();
      an((Ue) => pc(Ue, de) ? Ue : de);
    })), A.n >= 4) {
      A.owed = !0;
      return;
    }
    A.n++;
    const ye = Zt();
    an((de) => pc(de, ye) ? de : ye);
  }, [Zt]);
  T.useLayoutEffect(lt), T.useLayoutEffect(() => () => {
    rr.cancelLayoutRaf(kn.current.frame), kn.current = { n: 0, frame: 0, owed: !1 };
  }, []), T.useEffect(() => {
    const A = se.current;
    if (A)
      return A.addEventListener("transitionend", lt), A.addEventListener("animationend", lt), () => {
        A.removeEventListener("transitionend", lt), A.removeEventListener("animationend", lt);
      };
  }, [lt]);
  const qt = T.useCallback((A) => vt[A] ?? _c, [vt]), [Oi, Or] = T.useState(!0);
  T.useLayoutEffect(() => {
    Or(!0);
    let A = !0, ye = 0;
    const de = () => {
      ye = rr.layoutRaf(() => {
        ye = rr.layoutRaf(() => A && Or(!1));
      });
    };
    return !document.fonts || document.fonts.status === "loaded" ? de() : document.fonts.ready.then(() => A && de()), () => {
      A = !1, rr.cancelLayoutRaf(ye);
    };
  }, [E]);
  const un = T.useRef(0), Hn = T.useRef(0), cn = T.useRef(!1), dn = T.useRef(null), Jt = T.useCallback((A) => {
    Hn.current && !cn.current && Math.hypot(A.x - Ie.current.x, A.y - Ie.current.y) > 0.5 && (cn.current = !0, dn.current ?? (dn.current = performance.now() - Hn.current)), Ie.current = A, un.current = performance.now();
    const ye = P.current;
    ye && (ye.style.transform = `translate(${A.x}px, ${A.y}px)`, ye.removeAttribute("data-idle"));
  }, []), Bt = T.useCallback((A) => {
    typeof A == "object" && A !== null && "wide" in A && (A = Y.current === "compact" ? A.compact : A.wide);
    const ye = Cc(A);
    if (ye === null) return A;
    const de = se.current, Ue = de == null ? void 0 : de.querySelector(`[data-target="${ye}"]`);
    if (!de || !Ue)
      return zr(`no element with data-target="${ye}"`), Ie.current;
    const Ae = xl(de, Ue, D.current), it = typeof A == "string" ? { x: 0.5, y: 0.5 } : { x: A.x ?? 0.5, y: A.y ?? 0.5 };
    return { x: Ae.x + Ae.width * it.x, y: Ae.y + Ae.height * it.y };
  }, []);
  T.useLayoutEffect(() => {
    if (!z || !L) return;
    const A = se.current;
    L.forEach((ye) => {
      var de;
      return (de = A == null ? void 0 : A.querySelector(`[data-target="${ye}"]`)) == null ? void 0 : de.setAttribute("data-hover", "");
    });
  }), T.useLayoutEffect(() => {
    S && !Hn.current && Jt(Bt(pe()));
  }, [j, E]);
  const Vn = T.useRef(0), yt = T.useRef(0), Wt = T.useCallback(() => {
    var A;
    ++Vn.current, cancelAnimationFrame(yt.current), yt.current = 0, (A = se.current) == null || A.removeAttribute("data-settling");
  }, []), ir = T.useCallback((A = !1) => {
    var Ue, Ae, it, Ct, ft;
    Wt();
    const ye = Vn.current;
    if (Ut.current = !1, h(u), he((S == null ? void 0 : S.kind) ?? "pointer"), Pe((Se) => ({ ...Se, show: !1, down: !1 })), Oe(null), (Ue = se.current) == null || Ue.querySelectorAll("[data-hover],[data-pressed]").forEach((Se) => {
      Se.removeAttribute("data-hover"), Se.removeAttribute("data-pressed");
    }), (Ae = se.current) == null || Ae.removeAttribute("data-mark"), (it = se.current) == null || it.querySelectorAll("[data-scrolled]").forEach((Se) => {
      Se.scrollTop = 0, Se.removeAttribute("data-scrolled"), Rc(Se);
    }), (Ct = se.current) == null || Ct.querySelectorAll("[data-scrolling]").forEach((Se) => Se.removeAttribute("data-scrolling")), (ft = P.current) == null || ft.removeAttribute("data-pressed"), on.current = null, !S) return;
    if (!A) {
      yt.current = requestAnimationFrame(() => {
        var Se;
        yt.current = 0, Jt(Bt(pe())), (Se = ke.current) == null || Se.call(ke, Ie.current);
      });
      return;
    }
    const de = se.current;
    de == null || de.setAttribute("data-settling", ""), yt.current = requestAnimationFrame(() => {
      const Se = { ...Ie.current }, Je = Bt(pe()), bt = Lr(320 + Math.hypot(Je.x - Se.x, Je.y - Se.y) * 0.7, 380, 700), Sn = performance.now(), jn = () => {
        if (Vn.current !== ye) return;
        const sr = Math.min(1, (performance.now() - Sn) / bt), gt = Li(sr);
        Jt({ x: Se.x + (Je.x - Se.x) * gt, y: Se.y + (Je.y - Se.y) * gt }), sr < 1 ? yt.current = requestAnimationFrame(jn) : (yt.current = 0, de == null || de.removeAttribute("data-settling"));
      };
      jn();
    });
  }, [E]), Ir = T.useMemo(
    () => (A) => Hf(A, {
      rootRef: se,
      cursorRef: P,
      pos: Ie,
      hovered: on,
      kindRef: ze,
      keysRef: rt,
      dragging: Ut,
      autoUsed: $t,
      autoRef: ke,
      scaleRef: D,
      speed: re,
      layout: E,
      cursor: S,
      resolve: Bt,
      place: Jt,
      remeasure: lt,
      ripple: xe,
      setState: h,
      setKind: he,
      setKeys: Pe,
      setLastKeys: Oe
    }),
    [Bt, Jt, re, E]
    // eslint-disable-line react-hooks/exhaustive-deps
  );
  T.useEffect(() => {
    const A = se.current;
    if (z || !x)
      return ir(), A.removeAttribute("data-offscreen"), h(k ?? u), Wt;
    ir();
    const ye = _e.current;
    let de = null, Ue = !1, Ae = !1, it = !1;
    const Ct = (S == null ? void 0 : S.idle) ?? 4e3, ft = 1200;
    let Se = 0, Je = 0;
    const bt = () => {
      window.clearInterval(Se), !(!S || Ct === !1) && (un.current = performance.now(), Se = window.setInterval(() => {
        var fn;
        const Le = P.current;
        if (!Le) return;
        const wt = performance.now();
        if (!cn.current) {
          dn.current === null && wt - un.current > ft && Le.setAttribute("data-idle", "");
          return;
        }
        Le.hasAttribute("data-pressed") || (fn = se.current) != null && fn.querySelector("[data-hover]") ? un.current = wt : wt - un.current > Ct && Le.setAttribute("data-idle", "");
      }, 150));
    }, Sn = () => {
      Hn.current = performance.now(), cn.current = !1, window.clearTimeout(Je);
      const Le = P.current, wt = dn.current;
      Ct === !1 || !Le || wt === null || wt <= ft || (Le.setAttribute("data-idle", ""), Je = window.setTimeout(() => Le.removeAttribute("data-idle"), wt - 400));
    }, jn = () => {
      var Le;
      window.clearInterval(Se), window.clearTimeout(Je), Hn.current = 0, (Le = P.current) == null || Le.removeAttribute("data-idle");
    }, sr = () => {
      window.clearInterval(Se), window.clearTimeout(Je);
      const Le = P.current, wt = () => (Le == null ? void 0 : Le.hasAttribute("data-pressed")) || A.querySelector("[data-hover]");
      if (!S || Ct === !1 || !Le || Le.hasAttribute("data-idle") || wt()) return;
      const fn = (cn.current ? Ct : ft) - (performance.now() - un.current);
      Je = window.setTimeout(() => {
        wt() || Le.setAttribute("data-idle", "");
      }, Math.max(0, fn));
    }, gt = () => {
      if (de || it || !Ue || document.hidden || $ === "hover" && !Ae) return;
      Wt(), S && Jt(Bt(pe())), de = new AbortController();
      const Le = de.signal;
      bt();
      const wt = Ir(Le);
      (async () => {
        do {
          Sn();
          try {
            await x(wt);
          } catch (fn) {
            if (fn instanceof Tr) return;
            console.error("[stageshow] script error", fn), de = null, jn();
            return;
          }
          $ === "loop" && Mc() && Vf(y.current, u, Ie.current, S ? Bt(pe()) : null);
        } while ($ === "loop" && !Le.aborted);
        $ === "once" && !Le.aborted && (it = !0, sr());
      })();
    }, or = (Le = !1) => {
      jn(), de && (de.abort(), de = null, it || ir(Le));
    }, ar = () => A.toggleAttribute("data-offscreen", !Ue || document.hidden);
    ar();
    const jl = new IntersectionObserver(([Le]) => {
      Ue = Le.isIntersecting, ar(), Ue ? gt() : or();
    });
    jl.observe(ye);
    const Dr = () => {
      ar(), document.hidden ? or() : gt();
    };
    document.addEventListener("visibilitychange", Dr);
    const Fr = () => {
      Ae = !0, gt();
    }, $r = () => {
      Ae = !1, or(!0);
    };
    return $ === "hover" && (ye.addEventListener("pointerenter", Fr), ye.addEventListener("pointerleave", $r)), () => {
      jl.disconnect(), document.removeEventListener("visibilitychange", Dr), ye.removeEventListener("pointerenter", Fr), ye.removeEventListener("pointerleave", $r), jn(), de == null || de.abort(), de = null, ke.current = null, Wt();
    };
  }, [z, x, Ir, $, E]), T.useLayoutEffect(() => {
    var A;
    S && !z && !Ut.current && ((A = ke.current) == null || A.call(ke, Ie.current));
  }, [c]);
  const kl = T.useMemo(() => ({ theme: b, palette: G, fidelity: ue, layout: E }), [b, G, ue, E]), Sl = S && (!x || !z || S.still);
  return /* @__PURE__ */ s.jsx("div", { ref: _e, className: `ss-fit${V ? ` ${V}` : ""}`, style: { maxWidth: Ee ? void 0 : a, height: Me * j }, children: /* @__PURE__ */ s.jsxs(
    "div",
    {
      ref: se,
      className: "ss-stage",
      "data-specimen": fe || void 0,
      "data-unframed": I || void 0,
      "data-still": z || void 0,
      "data-placing": Oi || void 0,
      "data-theme": b,
      "data-palette": G,
      "data-greys": J === "cool" ? "cool" : void 0,
      "data-fidelity": ue,
      "data-layout": E,
      style: {
        width: ce,
        height: Me,
        marginLeft: mt || void 0,
        transform: `scale(${j})`,
        ...Ne,
        ...Z ? { "--ss-accent": Z, "--ss-accent-2": Z, "--ss-accent-soft": `color-mix(in srgb, ${Z} 14%, transparent)` } : null
      },
      children: [
        me && /* @__PURE__ */ s.jsx(
          "div",
          {
            className: "ss-ground",
            "aria-hidden": !0,
            style: Array.isArray(me) ? { "--ss-orb-1": me[0], "--ss-orb-2": me[1], ...me[2] ? { "--ss-orb-3": me[2] } : null } : void 0
          }
        ),
        /* @__PURE__ */ s.jsx(Lc.Provider, { value: z, children: /* @__PURE__ */ s.jsx(Pc.Provider, { value: kl, children: ge(c, qt, E) }) }),
        x && /* @__PURE__ */ s.jsx(Of, { rows: [sn, Ge], at: typeof ne == "string" ? ne : ne[E] }),
        Sl && /* @__PURE__ */ s.jsx(i0, { cursorRef: P, style: S.style, kind: te })
      ]
    }
  ) });
}
const u0 = ["var(--ss-ink-1)", "var(--ss-ink-2)", "var(--ss-ink-3)", "var(--ss-ink-4)", "var(--ss-ink-5)"];
function nt({ w: a, h: f = 6, tone: u = 3, r: x = 2, shrink: k, className: S, style: L, ...H }) {
  const O = k ?? (typeof a == "number" && a > f * 3);
  return /* @__PURE__ */ s.jsx("span", { ...H, className: `ss-bar${S ? ` ${S}` : ""}`, "data-shrink": O || void 0, style: { width: a, height: f, borderRadius: x, background: u0[u - 1], ...L } });
}
const c0 = { w: 402, h: 874, r: 64 }, yc = { a: 71, n: 2.31 }, d0 = { w: 393, h: 829, r: 42 }, f0 = { w: 412, h: 915, r: 38 }, p0 = {
  pro: { band: 3, glass: 10 },
  // Apple's photograph of the iPhone 18 Pro (its product bezel): the body runs
  // 16pt past the screen on every side; the image itself is drawn over it
  photo: { band: 0, glass: 16 },
  bezel: { band: 0, glass: 12 },
  soft: { band: 0, glass: 12.5 },
  bare: { band: 0, glass: 0 },
  silver: { band: 4, glass: 9 },
  clay: { band: 0, glass: 16 },
  outline: { band: 0, glass: 8 },
  android: { band: 2, glass: 9 }
}, h0 = {
  pro: [[13, "band"], [10, "var(--ss-phone-rim)"], [9.25, "var(--ss-phone-glass)"]],
  silver: [[13, "band"], [9, "var(--ss-phone-glass)"]],
  bezel: [[12, "var(--ss-phone-glass)"]],
  clay: [[16, "clay"], [1, "var(--ss-phone-seam)"]]
};
function m0(a, f, u, x) {
  const S = 2 / x, L = [];
  return [
    [a - u, u, 1, -1],
    [a - u, f - u, 1, 1],
    [u, f - u, -1, 1],
    [u, u, -1, -1]
  ].forEach(([O, ne, G, J], ue) => {
    for (let fe = 0; fe <= 32; fe++) {
      const I = fe / 32 * (Math.PI / 2), q = ue % 2 === 0 ? Math.sin(I) : Math.cos(I), Z = ue % 2 === 0 ? Math.cos(I) : Math.sin(I);
      L.push(`${(O + G * u * Math.pow(q, S)).toFixed(2)} ${(ne + J * u * Math.pow(Z, S)).toFixed(2)}`);
    }
  }), `M${L.join("L")}Z`;
}
function Tc({ width: a, frame: f = "pro", time: u = "9:41", island: x, status: k, dark: S, wallpaper: L, className: H, style: O, children: ne, ...G }) {
  const J = T.useRef(null), [ue, fe] = T.useState(!0);
  T.useEffect(() => {
    var se;
    if (f !== "photo" || !J.current) return;
    const ce = (se = getComputedStyle(J.current).backgroundImage.match(/url\(["']?([^"')]+)["']?\)/)) == null ? void 0 : se[1];
    if (!ce) return void fe(!1);
    let Me = !0;
    const _e = new Image();
    return _e.onerror = () => Me && fe(!1), _e.src = ce, () => {
      Me = !1;
    };
  }, [f, S]);
  const I = f === "photo" && !ue ? "pro" : f, { band: q, glass: Z } = p0[I], { fidelity: Ne } = o0(), me = I === "android" ? f0 : I === "soft" ? d0 : c0, Re = q + Z, ee = a / (me.w + Re * 2), V = (ve) => ve * ee, ge = T.useId().replace(/:/g, ""), E = I !== "android" && I !== "soft" ? m0(V(me.w), V(me.h), V(yc.a), yc.n) : null, oe = h0[I], Y = I === "pro" || I === "photo" || I === "bezel" || I === "silver" || I === "android", pe = x ?? (Y && I !== "photo"), Ee = k ?? Y;
  return /* @__PURE__ */ s.jsxs(
    "div",
    {
      ...G,
      className: `ss-phone${H ? ` ${H}` : ""}`,
      "data-frame": I,
      "data-dark": S || void 0,
      style: {
        width: a,
        height: V(me.h + Re * 2),
        padding: V(q),
        borderRadius: V(me.r + Re),
        "--ps": `${ee}px`,
        ...O
      },
      children: [
        (oe || I === "outline") && E && /* @__PURE__ */ s.jsxs("svg", { className: "ss-phone__bands", width: "100%", height: "100%", "aria-hidden": !0, children: [
          /* @__PURE__ */ s.jsxs("defs", { children: [
            /* @__PURE__ */ s.jsx("linearGradient", { id: `${ge}-band`, x1: "0.2", y1: "0", x2: "0.8", y2: "1", children: [0, 0.22, 0.48, 0.74, 1].map((ve, ce) => /* @__PURE__ */ s.jsx("stop", { offset: ve, style: { stopColor: `var(--ss-phone-band-${ce + 1})` } }, ve)) }),
            /* @__PURE__ */ s.jsxs("linearGradient", { id: `${ge}-clay`, x1: "0", y1: "0", x2: "0", y2: "1", children: [
              /* @__PURE__ */ s.jsx("stop", { offset: "0", style: { stopColor: "var(--ss-phone-clay-top)" } }),
              /* @__PURE__ */ s.jsx("stop", { offset: "1", style: { stopColor: "var(--ss-phone-clay-bottom)" } })
            ] }),
            I === "outline" && // Line art: a ring between 7 and 8pt out, cut from a mask so it is one hairline
            /* @__PURE__ */ s.jsxs("mask", { id: `${ge}-ring`, maskUnits: "userSpaceOnUse", x: "-50%", y: "-50%", width: "200%", height: "200%", children: [
              /* @__PURE__ */ s.jsx("path", { d: E, fill: "none", stroke: "#fff", strokeWidth: V(16) }),
              /* @__PURE__ */ s.jsx("path", { d: E, fill: "none", stroke: "#000", strokeWidth: V(16) - 2 })
            ] })
          ] }),
          /* @__PURE__ */ s.jsx("g", { transform: `translate(${V(Re)} ${V(Re)})`, strokeLinejoin: "round", children: I === "outline" ? /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
            /* @__PURE__ */ s.jsx("rect", { x: -V(9), y: -V(9), width: V(me.w + 18), height: V(me.h + 18), mask: `url(#${ge}-ring)`, style: { fill: "var(--ss-phone-line)" } }),
            /* @__PURE__ */ s.jsx("path", { d: E, fill: "none", strokeWidth: "2", style: { stroke: "var(--ss-line, rgba(0, 0, 0, 0.06))" } })
          ] }) : oe.map(([ve, ce]) => /* @__PURE__ */ s.jsx(
            "path",
            {
              d: E,
              fill: "none",
              strokeWidth: V(ve * 2),
              stroke: ce === "band" || ce === "clay" ? `url(#${ge}-${ce})` : void 0,
              style: ce === "band" || ce === "clay" ? void 0 : { stroke: ce }
            },
            ve
          )) })
        ] }),
        /* @__PURE__ */ s.jsx("div", { className: "ss-phone__glass", style: { padding: V(Z), borderRadius: V(me.r + Z) }, children: /* @__PURE__ */ s.jsx(
          "div",
          {
            className: "ss-phone__window",
            style: {
              width: V(me.w),
              height: V(me.h),
              borderRadius: E ? void 0 : V(me.r),
              clipPath: E ? `path('${E}')` : void 0
            },
            children: /* @__PURE__ */ s.jsxs(
              "div",
              {
                className: "ss-phone__screen",
                style: { width: me.w, height: me.h, transform: `scale(${ee})`, "--ss-screen-r": `${me.r}px`, ...L ? { background: L } : null },
                children: [
                  Ee && /* @__PURE__ */ s.jsxs("div", { className: "ss-phone__status", children: [
                    /* @__PURE__ */ s.jsx("span", { className: "ss-phone__time", children: Ne === "minimal" ? /* @__PURE__ */ s.jsx("span", { className: "ss-phone__time-bar" }) : u }),
                    /* @__PURE__ */ s.jsxs("span", { className: "ss-phone__glyphs", children: [
                      /* @__PURE__ */ s.jsx(v0, {}),
                      /* @__PURE__ */ s.jsx(y0, {}),
                      /* @__PURE__ */ s.jsx(g0, {})
                    ] })
                  ] }),
                  pe && /* @__PURE__ */ s.jsx("span", { className: "ss-phone__island" }),
                  /* @__PURE__ */ s.jsx("div", { className: "ss-phone__content", "data-status": Ee || void 0, children: ne }),
                  Y && /* @__PURE__ */ s.jsx("span", { className: "ss-phone__home" })
                ]
              }
            )
          }
        ) }),
        I === "photo" && // The bezel image is 450 × 920pt with the screen at (24, 23): laid over
        // the body so its cut-out frames the screen exactly
        /* @__PURE__ */ s.jsx("span", { ref: J, className: "ss-phone__photo", style: { left: V(-8), top: V(-7), width: V(450), height: V(920) } })
      ]
    }
  );
}
function v0() {
  return /* @__PURE__ */ s.jsx("svg", { viewBox: "0 0 20.33 13.67", width: "20.33", height: "13.67", className: "ss-phone__glyph ss-phone__signal", children: [6.33, 8.67, 11, 13.67].map((a, f) => /* @__PURE__ */ s.jsx("rect", { x: f * 5.667, y: 13.67 - a, width: 3.333, height: a, rx: 1.667, fill: "currentColor" }, f)) });
}
function y0() {
  return /* @__PURE__ */ s.jsx("svg", { viewBox: "0 0 19.33 14.33", width: "19.33", height: "14.33", className: "ss-phone__glyph ss-phone__wifi", children: /* @__PURE__ */ s.jsx("path", { fillRule: "evenodd", fill: "currentColor", d: "M0.415933 5.54283C0.902185 6.04412 1.66017 5.95818 2.27513 5.41393C4.30595 3.58064 6.83731 2.63535 9.66901 2.63535C12.5007 2.63535 15.0464 3.60928 17.0629 5.41393C17.6636 5.97251 18.4215 6.0298 18.9221 5.54283C19.4226 5.02722 19.4942 4.2538 18.9793 3.70954C16.8341 1.51819 13.3302 0 9.66901 0C6.00783 0 2.48965 1.53251 0.358727 3.72387C-0.156127 4.2538 -0.0989213 5.02722 0.415933 5.55715L0.415933 5.54283ZM3.94841 9.13779C4.50617 9.68205 5.22124 9.62476 5.85051 9.10915C6.88022 8.29276 8.25316 7.73418 9.66901 7.7485C11.0706 7.7485 12.4435 8.29276 13.4875 9.12347C14.1168 9.63908 14.8605 9.66773 15.4039 9.12347C15.9331 8.57921 16.0189 7.7485 15.4611 7.23289C14.0739 5.98683 11.9859 5.11315 9.68332 5.11315C7.38077 5.11315 5.27845 5.98683 3.9055 7.23289C3.41925 7.69121 3.31914 8.47896 3.96271 9.13779L3.94841 9.13779ZM8.72511 13.8929C9.34008 14.4801 9.98365 14.4801 10.5986 13.8929L11.757 12.7757C12.372 12.1742 12.5007 11.4151 11.7999 10.8995C11.2136 10.4841 10.4699 10.212 9.66901 10.212C8.86813 10.212 8.11015 10.4841 7.53809 10.9138C6.83731 11.4151 6.98033 12.1885 7.59529 12.7757L8.73942 13.8929L8.72511 13.8929Z" }) });
}
function g0() {
  return /* @__PURE__ */ s.jsxs("svg", { viewBox: "0 0 29.33 13.67", width: "29.33", height: "13.67", className: "ss-phone__glyph ss-phone__battery", children: [
    /* @__PURE__ */ s.jsx("path", { fill: "currentColor", d: "M0 6.4C0 4.15979 0 3.03969 0.435974 2.18404C0.819467 1.43139 1.43139 0.819467 2.18404 0.435974C3.03969 0 4.15979 0 6.4 0L19.933 0C22.1732 0 23.2933 0 24.149 0.435974C24.9016 0.819467 25.5135 1.43139 25.897 2.18404C26.333 3.03969 26.333 4.15979 26.333 6.4L26.333 7.26666C26.333 9.50687 26.333 10.627 25.897 11.4826C25.5135 12.2353 24.9016 12.8472 24.149 13.2307C23.2933 13.6667 22.1732 13.6667 19.933 13.6667L6.4 13.6667C4.15979 13.6667 3.03969 13.6667 2.18404 13.2307C1.43139 12.8472 0.819467 12.2353 0.435974 11.4826C0 10.627 0 9.50687 0 7.26666L0 6.4Z" }),
    /* @__PURE__ */ s.jsx("path", { fillRule: "evenodd", fill: "currentColor", transform: "translate(27.33 4.33)", d: "M0 0L0 5C0.601505 4.8625 2 3.75 2 2.5C2 1.25 0.601505 0.1375 0 0Z" })
  ] });
}
const w0 = new URL(
  /* @vite-ignore */
  ["..", "..", "assets", "icons", ""].join("/"),
  import.meta.url
).href, x0 = (a) => ({ "--src": `url(${w0}${a}.svg)` });
function Mo({ icon: a, size: f, badge: u, who: x = "S", color: k }) {
  const S = Ec(a);
  return /* @__PURE__ */ s.jsxs("span", { className: "cl-tile", style: { width: f, height: f, borderRadius: f * 0.3 }, children: [
    /* @__PURE__ */ s.jsx("span", { className: "cl-art", style: { width: f * 0.66, height: f * 0.66 }, dangerouslySetInnerHTML: { __html: S } }),
    u !== void 0 && /* @__PURE__ */ s.jsx("span", { className: "cl-who", "data-on": u || void 0, style: k ? { background: k } : void 0, children: x })
  ] });
}
async function k0(a) {
  await a.wait(700), a.mark("claim"), await a.click({ at: "claim", x: 0.64, y: 0.6 }), a.put({ claimed: !0 }), await a.wait(380), a.mark("badge"), await a.set({ badge: !0 }), await a.wait(1600);
}
const S0 = [
  [92, 58],
  [76, 64],
  [104, 52],
  [84, 60],
  [96, 48],
  [70, 56],
  [88, 62],
  [100, 50]
], j0 = [
  { icon: "bowl", title: "Breakfast", time: "7:30 AM", who: ["A", "var(--teal)"] },
  { icon: "walk", title: "Morning walk", time: "8:00 AM", who: ["A", "var(--teal)"] },
  { icon: "tree", title: "Afternoon potty", time: "2:00 PM" },
  { icon: "walk", title: "Evening walk", time: "5:30 PM" },
  { icon: "bowl", title: "Dinner", time: "6:00 PM", who: ["J", "var(--pink)"] },
  { icon: "pill", title: "Medication", time: "6:00 PM" }
];
function N0({ badge: a }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "cl-screen", children: [
    /* @__PURE__ */ s.jsx("div", { className: "cl-screen__title", children: "Tomorrow" }),
    /* @__PURE__ */ s.jsx("div", { className: "cl-grid", children: j0.map((f) => {
      var x, k;
      const u = f.title === "Evening walk";
      return /* @__PURE__ */ s.jsxs("div", { className: "cl-task", children: [
        /* @__PURE__ */ s.jsx(Mo, { icon: f.icon, size: 40, badge: u ? a : f.who ? !0 : void 0, who: (x = f.who) == null ? void 0 : x[0], color: (k = f.who) == null ? void 0 : k[1] }),
        /* @__PURE__ */ s.jsx("div", { className: "cl-card__title", children: f.title }),
        /* @__PURE__ */ s.jsx("div", { className: "cl-card__sub", children: f.time })
      ] }, f.title);
    }) })
  ] });
}
function E0({ width: a = 412, height: f = 342 }) {
  const u = a >= 640, x = 260;
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { claimed: !1, badge: !1 },
      poster: { claimed: !0, badge: !0 },
      play: "once",
      script: k0,
      cursor: { at: { x: a - 80, y: f - 40 }, style: "touch" },
      className: `mw-claim${a < 446 ? " is-narrow" : ""}${u ? " is-wide" : ""}`,
      children: (k) => /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
        /* @__PURE__ */ s.jsxs("div", { className: "cl-sheet", style: a < 446 ? { top: 76 } : u ? { right: x - 76 } : void 0, children: [
          /* @__PURE__ */ s.jsxs("div", { className: "cl-head", children: [
            /* @__PURE__ */ s.jsx(Mo, { icon: "walk", size: 50 }),
            /* @__PURE__ */ s.jsxs("div", { children: [
              /* @__PURE__ */ s.jsx("b", { children: "5:30 PM" }),
              /* @__PURE__ */ s.jsx("small", { children: "Tomorrow" })
            ] })
          ] }),
          /* @__PURE__ */ s.jsxs("div", { className: "cl-morph", "data-claimed": k.claimed || void 0, "data-target": "claim", children: [
            /* @__PURE__ */ s.jsxs("span", { className: "cl-morph__do", children: [
              /* @__PURE__ */ s.jsx("i", { className: "i", style: x0("hand") }),
              "I’ll do it"
            ] }),
            /* @__PURE__ */ s.jsxs("span", { className: "cl-morph__on", children: [
              /* @__PURE__ */ s.jsx("span", { className: "cl-avatar", children: "S" }),
              /* @__PURE__ */ s.jsx("b", { children: "You’re on it" }),
              /* @__PURE__ */ s.jsx("span", { className: "cl-release", children: "I can’t anymore" })
            ] })
          ] }),
          /* @__PURE__ */ s.jsx("div", { className: "cl-history", children: S0.map(([S, L], H) => /* @__PURE__ */ s.jsxs("div", { className: "cl-history__row", children: [
            /* @__PURE__ */ s.jsx("span", { className: "cl-history__dot" }),
            /* @__PURE__ */ s.jsx(nt, { w: S, h: 10, r: 5, tone: 3 }),
            /* @__PURE__ */ s.jsx(nt, { w: L, h: 10, r: 5, tone: 2 })
          ] }, H)) })
        ] }),
        u ? /* @__PURE__ */ s.jsx(Tc, { width: x, className: "cl-phone", wallpaper: "#f6f4f1", style: { right: -36 }, children: /* @__PURE__ */ s.jsx(N0, { badge: k.badge }) }) : /* @__PURE__ */ s.jsxs("div", { className: "cl-card", children: [
          /* @__PURE__ */ s.jsx(Mo, { icon: "walk", size: 40, badge: k.badge }),
          /* @__PURE__ */ s.jsx("div", { className: "cl-card__title", children: "Evening walk" }),
          /* @__PURE__ */ s.jsx("div", { className: "cl-card__sub", children: "5:30 PM" })
        ] })
      ] })
    }
  );
}
function lr({ delay: a = 0, children: f, ...u }) {
  const x = Ai(), [k, S] = T.useState(f);
  return T.useEffect(() => {
    if (!a || x) return S(f);
    const L = setTimeout(() => S(f), a);
    return () => clearTimeout(L);
  }, [f, a, x]), /* @__PURE__ */ s.jsx(_0, { ...u, children: a && !x ? k : f });
}
function _0({
  children: a,
  stagger: f = 45,
  variant: u = "roll",
  align: x,
  className: k,
  style: S
}) {
  const L = Ai(), [H, O] = T.useState({ text: a, head: 0, tail: 0, old: "", key: 0, numeric: !0 }), ne = T.useRef(null), G = T.useRef(null), J = T.useRef(null), ue = () => {
    if (!G.current || !ne.current) return 0;
    const $ = parseFloat(getComputedStyle(ne.current).height), E = $ > 0 ? ne.current.getBoundingClientRect().height / $ : 1;
    return G.current.getBoundingClientRect().width / (E || 1);
  }, [fe, I] = T.useState(x ?? "start");
  T.useLayoutEffect(() => {
    if (x) return I(x);
    const $ = G.current;
    if (!($ != null && $.parentElement)) return;
    let E = $;
    for (; E.parentElement && E.parentElement.childElementCount === 1 && Math.abs(E.parentElement.getBoundingClientRect().width - E.getBoundingClientRect().width) < 1; ) E = E.parentElement;
    const oe = E.parentElement;
    if (!oe) return;
    const Y = getComputedStyle(oe), pe = /flex/.test(Y.display) && Y.flexDirection.startsWith("row"), Ee = () => {
      const ce = E.previousElementSibling, Me = E.getBoundingClientRect(), _e = oe.getBoundingClientRect(), se = Math.abs(_e.right - parseFloat(Y.paddingRight) - parseFloat(Y.borderRightWidth) - Me.right) < 1, P = ce ? Me.left - ce.getBoundingClientRect().right - (parseFloat(Y.columnGap) || 0) : 0;
      return se && P > 1;
    }, ve = /right|end/.test(getComputedStyle($).textAlign) || pe && E === oe.lastElementChild && (/space-between|flex-end|^end/.test(Y.justifyContent) || Ee());
    I(ve ? "end" : "start");
  }, [x]), T.useEffect(() => {
    if (L) {
      O({ text: a, head: 0, tail: 0, old: "", key: 0, numeric: !0 });
      return;
    }
    if (H.text === a) return;
    const $ = H.text, E = a;
    let oe = 0;
    for (; oe < $.length && oe < E.length && $[oe] === E[oe]; ) oe++;
    let Y = 0;
    for (; Y < $.length - oe && Y < E.length - oe && $[$.length - 1 - Y] === E[E.length - 1 - Y]; ) Y++;
    const pe = /^[\d.,$€£%+\-−\s]*$/.test($.slice(oe, $.length - Y) + E.slice(oe, E.length - Y));
    if (!pe) {
      const ce = (Me) => Me === void 0 || /\s/.test(Me);
      for (; oe > 0 && !ce(E[oe - 1]) && !ce(E[oe]); ) oe--;
      for (; Y > 0 && !ce(E[E.length - Y - 1]) && !ce(E[E.length - Y]); ) Y--;
    }
    const Ee = H.key + 1;
    J.current = ue(), O({ text: E, head: oe, tail: Y, old: $.slice(oe, $.length - Y), key: Ee, numeric: pe });
    const ve = setTimeout(() => O((ce) => ce.key === Ee ? { ...ce, old: "" } : ce), 700);
    return () => clearTimeout(ve);
  }, [a, L]), T.useLayoutEffect(() => {
    const $ = ne.current, E = $ == null ? void 0 : $.querySelector("[data-live]"), oe = $ == null ? void 0 : $.querySelector("[data-out]");
    if (!$ || !E) return;
    const Y = (se) => parseFloat(getComputedStyle(se).width) || 0, pe = Y(E);
    if (L || H.key === 0) {
      $.style.transition = "none", $.style.width = `${pe}px`, J.current = null;
      return;
    }
    const Ee = ue() - Y($), ve = J.current;
    J.current = null;
    const ce = ve === null ? oe ? Y(oe) : 0 : Math.max(0, ve - Ee);
    if ($.style.transition = "none", $.style.width = `${ce}px`, $.offsetWidth, $.style.transition = "", u === "fade") {
      $.style.width = `${pe}px`;
      return;
    }
    const Me = Math.max(pe, ce, oe ? Y(oe) : 0);
    if ($.style.width = `${Me}px`, Me === pe) return;
    const _e = setTimeout(() => $.style.width = `${pe}px`, 360);
    return () => clearTimeout(_e);
  }, [H.key, L, L ? a : void 0]);
  const { text: q, head: Z, tail: Ne, old: me, key: Re, numeric: ee } = L ? { text: a, head: 0, tail: 0, old: "", key: 0, numeric: !0 } : H, V = q.slice(Z, q.length - Ne), ge = ee ? V.split("") : V.split(new RegExp("(?<=\\s)"));
  return /* @__PURE__ */ s.jsxs("span", { ref: G, className: `ss-roll${k ? ` ${k}` : ""}`, "data-variant": u, "data-align": fe, style: S, children: [
    q.slice(0, Z),
    /* @__PURE__ */ s.jsxs("span", { ref: ne, className: "ss-roll__mid", children: [
      me && /* @__PURE__ */ s.jsx("span", { className: "ss-roll__item", "data-out": !0, children: me }, `o${Re}`),
      /* @__PURE__ */ s.jsx("span", { className: "ss-roll__item", "data-live": !0, children: Re > 0 && u === "fade" ? /* @__PURE__ */ s.jsx("span", { className: "ss-roll__char", children: V }) : Re > 0 ? ge.map(($, E) => /* @__PURE__ */ s.jsx("span", { className: "ss-roll__char", style: { animationDelay: `${E * f}ms` }, children: $ }, E)) : V }, `n${Re}`)
    ] }),
    q.slice(q.length - Ne)
  ] });
}
async function C0(a) {
  await a.wait(800), a.mark("reveal"), await a.click("eye"), await a.set({ shown: !0 }), await a.wait(1600);
}
function So({ icon: a, label: f, children: u, action: x }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "gi-row", children: [
    /* @__PURE__ */ s.jsx(Xe, { name: a, className: "gi-icon" }),
    /* @__PURE__ */ s.jsxs("div", { className: "gi-text", children: [
      /* @__PURE__ */ s.jsx("div", { className: "gi-label", children: f }),
      /* @__PURE__ */ s.jsx("div", { className: "gi-value", children: u })
    ] }),
    x
  ] });
}
function R0({ width: a = 300, height: f = 342 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { shown: !1 },
      poster: { shown: !0 },
      play: "once",
      script: C0,
      cursor: { at: { x: a - 40, y: f - 40 }, style: "touch" },
      className: "mw-gettingin",
      children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "gi-card", children: [
        /* @__PURE__ */ s.jsx(So, { icon: "map-pin", label: "Address", action: /* @__PURE__ */ s.jsx("span", { className: "gi-act", children: /* @__PURE__ */ s.jsx(Xe, { name: "copy" }) }), children: "418 Juniper St, Apt 3" }),
        /* @__PURE__ */ s.jsx(
          So,
          {
            icon: "lock",
            label: "Lockbox code",
            action: /* @__PURE__ */ s.jsxs("span", { className: "gi-act gi-eye", "data-target": "eye", "data-shown": u.shown || void 0, children: [
              /* @__PURE__ */ s.jsx(Xe, { name: "eye", className: "gi-eye__open" }),
              /* @__PURE__ */ s.jsx(Xe, { name: "eye-off", className: "gi-eye__off" })
            ] }),
            children: /* @__PURE__ */ s.jsx("span", { className: "gi-code", children: /* @__PURE__ */ s.jsx(lr, { children: u.shown ? "1934" : "••••" }) })
          }
        ),
        /* @__PURE__ */ s.jsx(So, { icon: "wifi", label: "Wi‑Fi", children: "Juniper Guest" }),
        /* @__PURE__ */ s.jsxs("div", { className: "gi-row", children: [
          /* @__PURE__ */ s.jsx(Xe, { name: "note", className: "gi-icon" }),
          /* @__PURE__ */ s.jsxs("div", { className: "gi-text gi-filler", children: [
            /* @__PURE__ */ s.jsx(nt, { w: 46, h: 10, r: 5, tone: 3 }),
            /* @__PURE__ */ s.jsx(nt, { w: 150, h: 10, r: 5, tone: 2 }),
            /* @__PURE__ */ s.jsx(nt, { w: 110, h: 10, r: 5, tone: 2 })
          ] })
        ] })
      ] })
    }
  );
}
const M0 = "012345678901234567890123456789".split(""), Pi = 10, P0 = (a) => {
  const f = /^(.*\d)(\s*)([^\d\s.,]+)$/.exec(a);
  return f ? { head: f[1], space: f[2].length > 0, unit: f[3] } : { head: a, space: !1, unit: "" };
}, gc = (a) => {
  const f = [];
  for (let u = a.length - 1; u >= 0; u--) {
    const x = a[u];
    x >= "0" && x <= "9" && f.push(Number(x));
  }
  return f;
};
function L0({ value: a, format: f = (H) => Math.round(H).toLocaleString("en-US"), duration: u = 700, stagger: x = 45, className: k, style: S, ...L }) {
  const H = Ai(), O = T.useRef(null), ne = f(a), { head: G, space: J, unit: ue } = P0(ne), fe = G.split(""), I = gc(ne), [q, Z] = T.useState(() => I.map((ee) => Pi + ee)), Ne = T.useRef({ text: ne, value: a, idx: q });
  Ne.current.idx = q;
  const me = T.useRef(!1);
  T.useLayoutEffect(() => {
    const ee = O.current;
    if (!ee) return;
    const V = Ne.current;
    if (V.text === ne) return;
    const ge = H || u <= 0 || !!ee.closest("[data-instant], [data-offscreen]"), $ = gc(V.text), E = a >= V.value, oe = I.map((Y, pe) => {
      const Ee = $[pe], ve = V.idx[pe];
      return Ee === void 0 || ve === void 0 || ge ? Pi + Y : Ee === Y ? ve : E ? ve + (Y - Ee + 10) % 10 : ve - (Ee - Y + 10) % 10;
    });
    if (ee.toggleAttribute("data-snap", ge), !ge) {
      for (const Y of Array.from(ee.querySelectorAll(".ss-count__strip"))) getComputedStyle(Y).transform;
      ee.setAttribute("data-rolling", "");
    }
    Ne.current = { text: ne, value: a, idx: oe }, Z(oe);
  }, [ne, a, H, u]), T.useEffect(() => {
    const ee = O.current;
    if (!ee || !ee.hasAttribute("data-rolling")) return;
    const V = window.setTimeout(() => {
      ee.setAttribute("data-snap", ""), me.current = !0;
      const ge = I.map(($) => Pi + $);
      Ne.current.idx = ge, Z(ge), ee.removeAttribute("data-rolling");
    }, u + x * I.length + 60);
    return () => window.clearTimeout(V);
  }, [q]), T.useLayoutEffect(() => {
    const ee = O.current;
    if (!(!ee || !me.current)) {
      me.current = !1;
      for (const V of Array.from(ee.querySelectorAll(".ss-count__strip"))) getComputedStyle(V).transform;
      ee.removeAttribute("data-snap");
    }
  }, [q]);
  let Re = I.length;
  return /* @__PURE__ */ s.jsxs("span", { ...L, ref: O, className: `ss-count${k ? ` ${k}` : ""}`, style: S, "aria-label": ne, children: [
    fe.map((ee, V) => {
      if (ee < "0" || ee > "9") return /* @__PURE__ */ s.jsx("span", { className: "ss-count__char", "aria-hidden": !0, children: ee }, `s${V}-${ee}`);
      const ge = --Re, $ = q[ge] ?? Pi + Number(ee);
      return /* @__PURE__ */ s.jsx("span", { className: "ss-count__digit", "data-crop": !0, "aria-hidden": !0, children: /* @__PURE__ */ s.jsx(
        "span",
        {
          className: "ss-count__strip",
          style: { transform: `translateY(${-$}em)`, transitionDuration: `${u}ms`, transitionDelay: `${ge * x}ms` },
          children: M0.map((E, oe) => /* @__PURE__ */ s.jsx("span", { children: E }, oe))
        }
      ) }, `d${ge}`);
    }),
    ue && /* @__PURE__ */ s.jsx("span", { className: "ss-count__unit", "data-space": J || void 0, "aria-hidden": !0, children: ue })
  ] });
}
async function T0(a) {
  await a.wait(800), a.mark("tick"), await a.click("box"), await a.set({ done: !0 }), await a.wait(1800);
}
const z0 = new URL(
  /* @vite-ignore */
  ["..", "..", "assets", ""].join("/"),
  import.meta.url
).href, A0 = ["app-icon.png", "cal", "ios/photos.png", "ios/maps.png", "ios/messages.png", "ios/health.png", "ios/reminders.png", "ios/safari.png"], O0 = 338;
function I0({ width: a = 350, height: f = 342 }) {
  const u = Math.min(300, a - 56);
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { done: !1 },
      poster: { done: !0 },
      play: "once",
      script: T0,
      cursor: { at: { x: a - 40, y: f - 30 }, style: "touch" },
      className: "mw-home",
      children: (x) => /* @__PURE__ */ s.jsx(Tc, { width: u, className: "hm-phone", wallpaper: "linear-gradient(170deg, #fdf3e7 0%, #fbe3d1 55%, #f5d3c2 100%)", style: { left: (a - u) / 2 }, children: /* @__PURE__ */ s.jsxs("div", { className: "hm-screen", style: { width: O0 }, children: [
        /* @__PURE__ */ s.jsxs("div", { className: "hm-widget", children: [
          /* @__PURE__ */ s.jsxs("div", { className: "hm-head", children: [
            /* @__PURE__ */ s.jsx(Xe, { name: "dog-fill", className: "hm-dog" }),
            /* @__PURE__ */ s.jsx("span", { children: "Marlow" }),
            /* @__PURE__ */ s.jsxs("span", { className: "hm-count", children: [
              /* @__PURE__ */ s.jsx(L0, { value: x.done ? 3 : 2 }),
              "/6"
            ] })
          ] }),
          /* @__PURE__ */ s.jsxs("div", { className: "hm-rows", children: [
            /* @__PURE__ */ s.jsxs("div", { className: "hm-row", "data-done": x.done || void 0, children: [
              /* @__PURE__ */ s.jsx("span", { className: "hm-tile", children: /* @__PURE__ */ s.jsx(Ar, { name: "drop" }) }),
              /* @__PURE__ */ s.jsxs("div", { className: "hm-text", children: [
                /* @__PURE__ */ s.jsx("b", { children: "Fresh water" }),
                /* @__PURE__ */ s.jsxs("small", { children: [
                  /* @__PURE__ */ s.jsx("span", { className: "hm-check", children: /* @__PURE__ */ s.jsx(Xe, { name: "check-circle" }) }),
                  /* @__PURE__ */ s.jsx(lr, { children: x.done ? "Done at 8:15 AM" : "8:15 AM" })
                ] })
              ] }),
              /* @__PURE__ */ s.jsx("span", { className: "hm-box", "data-target": "box", children: /* @__PURE__ */ s.jsx("svg", { viewBox: "0 0 24 24", "aria-hidden": !0, children: /* @__PURE__ */ s.jsx("path", { pathLength: "1", d: "M5 12.5L9.6 17L19 7.5" }) }) })
            ] }),
            /* @__PURE__ */ s.jsxs("div", { className: "hm-row", children: [
              /* @__PURE__ */ s.jsx("span", { className: "hm-tile", children: /* @__PURE__ */ s.jsx(Ar, { name: "ball" }) }),
              /* @__PURE__ */ s.jsxs("div", { className: "hm-text", children: [
                /* @__PURE__ */ s.jsx("b", { children: "Park time" }),
                /* @__PURE__ */ s.jsx("small", { children: "12:00 PM" })
              ] }),
              /* @__PURE__ */ s.jsx("span", { className: "hm-box" })
            ] })
          ] })
        ] }),
        /* @__PURE__ */ s.jsx("div", { className: "hm-grid", children: A0.map(
          (k) => k === "cal" ? /* @__PURE__ */ s.jsxs("span", { className: "hm-app", "data-dim": !0, children: [
            /* @__PURE__ */ s.jsxs("span", { className: "hm-icon hm-cal", children: [
              /* @__PURE__ */ s.jsx("small", { children: "Fri" }),
              /* @__PURE__ */ s.jsx("b", { children: "11" })
            ] }),
            /* @__PURE__ */ s.jsx("i", {})
          ] }, k) : /* @__PURE__ */ s.jsxs("span", { className: "hm-app", "data-dim": k !== "app-icon.png" || void 0, children: [
            /* @__PURE__ */ s.jsx("img", { className: "hm-icon", src: z0 + k, alt: "" }),
            /* @__PURE__ */ s.jsx("i", {})
          ] }, k)
        ) })
      ] }) })
    }
  );
}
async function D0(a) {
  await a.wait(1e3), a.mark("swipe");
  const f = a.rect("top"), u = f.y + f.height * 0.55, x = f.x + f.width * 0.78;
  await a.move({ x, y: u }), await a.wait(180), await a.drag({ x: x - 6, y: u }, (k) => a.put({ dx: k.x - x }), { duration: 160 }), await a.set({ gone: !0 }), await a.wait(1600);
}
function F0() {
  return /* @__PURE__ */ s.jsxs("svg", { className: "mt-park", viewBox: "0 0 340 180", preserveAspectRatio: "xMidYMax slice", "aria-hidden": !0, children: [
    /* @__PURE__ */ s.jsx("rect", { width: "340", height: "180", fill: "#DDF0FF" }),
    /* @__PURE__ */ s.jsx("circle", { cx: "292", cy: "34", r: "16", fill: "#FFE07A" }),
    /* @__PURE__ */ s.jsx("ellipse", { cx: "60", cy: "44", rx: "26", ry: "9", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("ellipse", { cx: "78", cy: "38", rx: "16", ry: "9", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("ellipse", { cx: "214", cy: "28", rx: "20", ry: "7", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("path", { d: "M0 118C60 92 120 96 180 112S290 100 340 92V180H0Z", fill: "#A9DB7A" }),
    /* @__PURE__ */ s.jsx("path", { d: "M0 146C80 128 150 130 210 140S300 134 340 128V180H0Z", fill: "#7CC75C" }),
    /* @__PURE__ */ s.jsxs("g", { stroke: "#5DAA45", strokeWidth: "2", strokeLinecap: "round", fill: "none", children: [
      /* @__PURE__ */ s.jsx("path", { d: "M28 160l-3-7M31 160l1-8M34 160l4-6" }),
      /* @__PURE__ */ s.jsx("path", { d: "M118 168l-3-7M121 168l1-8M124 168l4-6" }),
      /* @__PURE__ */ s.jsx("path", { d: "M248 162l-3-7M251 162l1-8M254 162l4-6" }),
      /* @__PURE__ */ s.jsx("path", { d: "M312 170l-3-7M315 170l1-8M318 170l4-6" })
    ] })
  ] });
}
function $0() {
  const a = T.useRef(null);
  return T.useEffect(() => {
    const f = a.current;
    if (!f) return;
    f.innerHTML = "";
    const u = document.createElement("div");
    u.style.cssText = "position:fixed;left:-9999px;top:0;width:84px;visibility:hidden;pointer-events:none", document.body.appendChild(u);
    const x = jf(u);
    let k = !0;
    return requestAnimationFrame(() => requestAnimationFrame(() => {
      x.setRunning(!1);
      const S = u.querySelector("svg");
      if (k && S) {
        for (const H of S.querySelectorAll("*")) {
          const O = getComputedStyle(H);
          for (const ne of ["fill", "stroke", "stroke-width", "opacity", "display"]) H.style.setProperty(ne, O.getPropertyValue(ne));
        }
        S.removeAttribute("class");
        const L = new Image();
        L.alt = "", L.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(new XMLSerializer().serializeToString(S)), f.appendChild(L);
      }
      u.remove();
    })), () => {
      k = !1, x.setRunning(!1), u.remove();
    };
  }, []), /* @__PURE__ */ s.jsx("div", { className: "mt-dog", ref: a });
}
const U0 = [
  ["bowl", "Breakfast", "7:30 AM"],
  ["walk", "Walk", "8:00 AM"],
  ["tree", "Afternoon potty", "2:00 PM"],
  ["bowl", "Dinner", "6:00 PM"]
];
function B0({ width: a = 480, height: f = 342 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { dx: 0, gone: !1 },
      poster: { dx: 0, gone: !0 },
      play: "once",
      script: D0,
      cursor: { at: { x: a - 40, y: f - 30 }, style: "touch" },
      className: "mw-meet",
      children: (u) => {
        const x = u.gone ? 1 : 0, k = (S) => {
          if (S < x) return { transform: `translateX(${-a - 120}px) rotate(-6deg)` };
          if (S === x) return { transform: `translateX(${S === 0 ? u.dx : 0}px) rotate(${(S === 0 ? u.dx : 0) / 40}deg)` };
          const L = Math.min(S - x, 2);
          return { transform: `translateY(${14 * L}px) scale(${1 - 2 * (12 + 12 * L) / (a - 68)})` };
        };
        return /* @__PURE__ */ s.jsxs("div", { className: "mt-stack", children: [
          /* @__PURE__ */ s.jsxs("div", { className: "mt-card", "data-throw": u.gone || void 0, "data-held": !u.gone && u.dx !== 0 ? !0 : void 0, style: { ...k(0), zIndex: 4, "--band": "var(--orange-shade)" }, "data-target": "top", children: [
            /* @__PURE__ */ s.jsxs("div", { className: "mt-band", children: [
              /* @__PURE__ */ s.jsx("span", { className: "mt-title", children: "This is Max!" }),
              /* @__PURE__ */ s.jsx(Xe, { name: "paw", className: "mt-mark" })
            ] }),
            /* @__PURE__ */ s.jsxs("div", { className: "mt-body", children: [
              /* @__PURE__ */ s.jsxs("div", { className: "mt-photo", children: [
                /* @__PURE__ */ s.jsx(F0, {}),
                /* @__PURE__ */ s.jsx($0, {})
              ] }),
              /* @__PURE__ */ s.jsx("div", { className: "mt-about", children: "A 3-year-old cocker spaniel and a gentle soul who greets everyone at the door." })
            ] }),
            /* @__PURE__ */ s.jsx("div", { className: "mt-pill", children: "1 of 4" })
          ] }),
          /* @__PURE__ */ s.jsxs("div", { className: "mt-card", style: { ...k(1), zIndex: 3, "--band": "var(--blue)" }, children: [
            /* @__PURE__ */ s.jsxs("div", { className: "mt-band", children: [
              /* @__PURE__ */ s.jsx("span", { className: "mt-title", children: "Here’s the routine" }),
              /* @__PURE__ */ s.jsx(Xe, { name: "clock", className: "mt-mark" })
            ] }),
            /* @__PURE__ */ s.jsx("div", { className: "mt-body", children: U0.map(([S, L, H]) => /* @__PURE__ */ s.jsxs("div", { className: "mt-row", children: [
              /* @__PURE__ */ s.jsx("span", { className: "mt-tile", children: /* @__PURE__ */ s.jsx(Ar, { name: S }) }),
              /* @__PURE__ */ s.jsx("b", { children: L }),
              /* @__PURE__ */ s.jsx("span", { children: H })
            ] }, L)) }),
            /* @__PURE__ */ s.jsx("div", { className: "mt-pill", children: "2 of 4" })
          ] }),
          /* @__PURE__ */ s.jsx("div", { className: "mt-card mt-card--back", style: { ...k(2), zIndex: 2, "--band": "var(--purple)" } }),
          /* @__PURE__ */ s.jsx("div", { className: "mt-card mt-card--back", style: { ...k(3), zIndex: 1, "--band": "var(--red)" } })
        ] });
      }
    }
  );
}
const Ti = ["breakfast 7:30 ~ 1 cup", "walk before 9, he whines!", "pill w/ dinner (6pm!)", "potty before bed, ~10", "2 treats a day, max", "NO grapes / choc!!"], wc = [
  { icon: "bowl", title: "Breakfast", detail: "7:30 AM, 1 cup" },
  { icon: "walk", title: "Morning walk", detail: "Before 9:00 AM" },
  { icon: "pill", title: "Medication", detail: "6:00 PM, with food" },
  { icon: "tree", title: "Bedtime potty", detail: "10:00 PM" },
  { icon: "bone", title: "Treats", detail: "2 a day" },
  { no: !0, title: "Must not eat", detail: "Grapes, chocolate" }
], xc = Ti.slice(2), zc = 2400, W0 = (a) => async (f) => {
  const u = a === 4 ? zc : 520 + 440 * (a - 1) + 400;
  await f.wait(600), f.mark("scan"), f.put({ scanning: !0 });
  for (let x = 1; x <= a; x++)
    await f.wait(x === 1 ? 520 : 440), f.put({ line: x });
  await f.wait(u - 520 - 440 * (a - 1)), await f.set({ scanning: !1 }), await f.wait(1600);
};
function H0({ width: a = 480, height: f = 342 }) {
  const u = a < 476, x = a >= 640, k = x ? Ti.length : u && f < 400 ? 2 : xc.length, S = x ? Ti : Ti.slice(2, 2 + k), L = x ? wc : wc.slice(2, 2 + k), H = k === 4 ? zc : 520 + 440 * (k - 1) + 400, O = T.useMemo(() => W0(k), [k]);
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { line: 0, scanning: !1 },
      poster: { line: k, scanning: !1 },
      play: "once",
      script: O,
      className: `mw-scan${u ? " is-narrow" : ""}${k < xc.length ? " is-short" : ""}${x ? " is-wide" : ""}`,
      children: (ne) => /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
        /* @__PURE__ */ s.jsxs("div", { className: "sc-note", children: [
          /* @__PURE__ */ s.jsx("div", { className: "sc-laser", "data-on": ne.scanning || void 0, style: { animationDuration: `${H}ms`, "--sweep": `${k * 30 + 30}px` } }),
          S.map((G, J) => /* @__PURE__ */ s.jsx("p", { "data-read": ne.line > J || void 0, children: G }, J))
        ] }),
        /* @__PURE__ */ s.jsx("div", { className: "sc-cards", children: L.map((G, J) => /* @__PURE__ */ s.jsxs("div", { className: "sc-card", "data-in": ne.line > J || void 0, children: [
          /* @__PURE__ */ s.jsx("span", { className: `sc-tile${G.no ? " sc-tile--no" : ""}`, children: G.no ? /* @__PURE__ */ s.jsx(Xe, { name: "cross-circle" }) : /* @__PURE__ */ s.jsx(Ar, { name: G.icon }) }),
          /* @__PURE__ */ s.jsxs("div", { className: "sc-text", children: [
            /* @__PURE__ */ s.jsx("b", { children: G.title }),
            /* @__PURE__ */ s.jsx("small", { children: G.detail })
          ] })
        ] }, G.title)) })
      ] })
    }
  );
}
const jo = {
  cat: { plural: "cats", icon: "bowl", task: "Breakfast", time: "7:30 AM" },
  rabbit: { plural: "rabbits", icon: "leaf", task: "Fresh greens", time: "8:30 AM" },
  dog: { plural: "dogs", icon: "walk", task: "Morning walk", time: "7:00 AM" }
};
async function V0(a) {
  await a.wait(700), a.mark("pick"), await a.click("cat"), await a.set({ pet: "cat" }), await a.wait(320), await a.set({ routine: !0 }), await a.wait(1100), await a.click("rabbit"), await a.set({ pet: "rabbit" }), await a.wait(1100), await a.click("dog"), await a.set({ pet: "dog" }), await a.wait(1600);
}
const Q0 = [
  ["dog", "Dog"],
  ["cat", "Cat"],
  ["rabbit", "Rabbit"],
  ["bird", "Bird"],
  ["fish", "Fish"],
  ["tortoise", "Tortoise"],
  ["hamster", "Hamster"],
  ["lizard", "Lizard"]
];
function K0({ width: a = 340, height: f = 360 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { pet: null, routine: !1 },
      poster: { pet: "dog", routine: !0 },
      play: "once",
      script: V0,
      cursor: { at: { x: a - 40, y: f - 30 }, style: "touch" },
      className: "mw-profile",
      children: (u) => {
        const x = jo[u.pet ?? "cat"];
        return /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
          /* @__PURE__ */ s.jsx("div", { className: "pf-grid", children: Q0.map(([k, S]) => /* @__PURE__ */ s.jsxs("span", { className: "pf-pet", "data-on": u.pet === k || void 0, "data-target": k in jo ? k : void 0, children: [
            /* @__PURE__ */ s.jsx("span", { className: "pf-tile-pet", children: /* @__PURE__ */ s.jsx(Xe, { name: k, className: "pf-glyph" }) }),
            /* @__PURE__ */ s.jsx("span", { className: "pf-name", children: S })
          ] }, k)) }),
          /* @__PURE__ */ s.jsxs("div", { className: "pf-routine", "data-in": u.routine || void 0, children: [
            /* @__PURE__ */ s.jsxs("div", { className: "pf-head", children: [
              /* @__PURE__ */ s.jsx(Xe, { name: "clipboard", className: "pf-spark" }),
              /* @__PURE__ */ s.jsx(lr, { children: `Starter routine for ${x.plural}` })
            ] }),
            /* @__PURE__ */ s.jsxs("div", { className: "pf-row", children: [
              /* @__PURE__ */ s.jsx("span", { className: "pf-tile pf-tile--swap", children: Object.values(jo).map((k) => /* @__PURE__ */ s.jsx("span", { className: "pf-swap", "data-on": k.icon === x.icon || void 0, children: /* @__PURE__ */ s.jsx(Ar, { name: k.icon }) }, k.icon)) }),
              /* @__PURE__ */ s.jsx("b", { children: /* @__PURE__ */ s.jsx(lr, { children: x.task }) }),
              /* @__PURE__ */ s.jsx("span", { children: /* @__PURE__ */ s.jsx(lr, { children: x.time }) })
            ] }),
            /* @__PURE__ */ s.jsxs("div", { className: "pf-row pf-row--filler", children: [
              /* @__PURE__ */ s.jsx("span", { className: "pf-tile" }),
              /* @__PURE__ */ s.jsx(nt, { w: 96, h: 8, r: 4 }),
              /* @__PURE__ */ s.jsx(nt, { w: 52, h: 8, r: 4, style: { marginLeft: "auto" } })
            ] })
          ] })
        ] });
      }
    }
  );
}
async function Y0(a) {
  await a.wait(700), a.mark("invite"), await a.click("invite"), await a.set({ jo: !0 }), await a.wait(1100), await a.set({ joined: !0 }), await a.wait(1600);
}
function No({ initial: a, color: f, name: u, role: x, children: k, className: S, ...L }) {
  return /* @__PURE__ */ s.jsxs("div", { className: `iv-person${S ? ` ${S}` : ""}`, ...L, children: [
    /* @__PURE__ */ s.jsx("span", { className: "iv-initial", style: { background: f }, children: a }),
    /* @__PURE__ */ s.jsxs("div", { className: "iv-who", children: [
      /* @__PURE__ */ s.jsx("div", { className: "iv-name", children: u }),
      /* @__PURE__ */ s.jsx("div", { className: "iv-role", children: x })
    ] }),
    k
  ] });
}
function X0({ width: a = 340, height: f = 360 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { jo: !1, joined: !1 },
      poster: { jo: !0, joined: !0 },
      play: "once",
      script: Y0,
      cursor: { at: { x: a - 40, y: f - 30 }, style: "touch" },
      className: "mw-invite",
      children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "iv-card", children: [
        /* @__PURE__ */ s.jsxs("div", { className: "iv-head", children: [
          /* @__PURE__ */ s.jsx("b", { children: "People" }),
          /* @__PURE__ */ s.jsxs("span", { className: "iv-invite", "data-target": "invite", children: [
            /* @__PURE__ */ s.jsx(Xe, { name: "person-plus", className: "iv-plus" }),
            "Invite"
          ] })
        ] }),
        /* @__PURE__ */ s.jsx(No, { initial: "S", color: "var(--purple)", name: "Sam", role: "Owner" }),
        /* @__PURE__ */ s.jsx(No, { initial: "A", color: "var(--teal)", name: "Alex", role: "Sitter, Dec 12 to 15", children: /* @__PURE__ */ s.jsx("span", { className: "iv-badge", "data-green": !0, children: "Joined" }) }),
        /* @__PURE__ */ s.jsx(No, { initial: "J", color: "var(--pink)", name: "Jo", role: "Neighbor", className: "iv-person--new", "data-in": u.jo || void 0, children: /* @__PURE__ */ s.jsx("span", { className: "iv-badge", "data-green": u.joined || void 0, children: /* @__PURE__ */ s.jsx(lr, { children: u.joined ? "Joined" : "Invited" }) }) }),
        /* @__PURE__ */ s.jsxs("div", { className: "iv-person iv-filler", children: [
          /* @__PURE__ */ s.jsx("span", { className: "iv-initial" }),
          /* @__PURE__ */ s.jsxs("div", { className: "iv-bars", children: [
            /* @__PURE__ */ s.jsx(nt, { w: 72, h: 8, r: 4 }),
            /* @__PURE__ */ s.jsx(nt, { w: 110, h: 8, r: 4 })
          ] })
        ] })
      ] })
    }
  );
}
async function G0(a) {
  await a.wait(1e3), a.mark("arrive"), await a.set({ arrived: !0 }), await a.wait(1800);
}
function kc({ icon: a, initial: f, color: u, title: x, ago: k, body: S, dot: L, rowRef: H, fresh: O }) {
  return /* @__PURE__ */ s.jsxs("div", { ref: H, className: `up-row${O !== void 0 ? " up-new" : ""}`, "data-in": O || void 0, children: [
    /* @__PURE__ */ s.jsx("span", { className: "up-icon", children: /* @__PURE__ */ s.jsx(Ar, { name: a }) }),
    /* @__PURE__ */ s.jsxs("div", { className: "up-main", children: [
      /* @__PURE__ */ s.jsx("span", { className: "up-initial", style: { background: u }, children: f }),
      /* @__PURE__ */ s.jsxs("div", { className: "up-line", children: [
        /* @__PURE__ */ s.jsxs("div", { children: [
          /* @__PURE__ */ s.jsx("b", { children: x }),
          " ",
          /* @__PURE__ */ s.jsx("span", { className: "up-ago", children: k }),
          S && /* @__PURE__ */ s.jsx("span", { className: "up-body", children: S })
        ] }),
        L && /* @__PURE__ */ s.jsx("span", { className: "up-dot" })
      ] })
    ] })
  ] });
}
function Z0({ width: a = 340, height: f = 360 }) {
  const u = T.useRef(null), [x, k] = T.useState(0);
  return T.useLayoutEffect(() => {
    const S = u.current;
    if (!S) return;
    k(S.offsetHeight);
    const L = new ResizeObserver(() => k(S.offsetHeight));
    return L.observe(S), () => L.disconnect();
  }, []), /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: a,
      height: f,
      initial: { arrived: !1 },
      poster: { arrived: !0 },
      play: "once",
      script: G0,
      cursor: { at: { x: a - 40, y: f - 30 }, style: "touch" },
      className: "mw-updates",
      children: (S) => /* @__PURE__ */ s.jsxs("div", { className: "up-sheet", children: [
        /* @__PURE__ */ s.jsxs("div", { className: "up-bar", children: [
          /* @__PURE__ */ s.jsx("b", { children: "Updates" }),
          /* @__PURE__ */ s.jsx("span", { className: "up-close", children: /* @__PURE__ */ s.jsx(Xe, { name: "cross" }) })
        ] }),
        /* @__PURE__ */ s.jsxs("div", { className: "up-list", children: [
          /* @__PURE__ */ s.jsx(kc, { rowRef: u, fresh: S.arrived, icon: "comb", initial: "J", color: "var(--pink)", title: "Jo did Brushing", ago: "now", dot: !0 }),
          /* @__PURE__ */ s.jsxs("div", { className: "up-track", style: { transform: S.arrived ? `translateY(${x}px)` : "none" }, children: [
            /* @__PURE__ */ s.jsx(kc, { icon: "paper-plane", initial: "A", color: "var(--teal)", title: "Alex posted an update", ago: "2m", body: "Napping in the sun after the park.", dot: !0 }),
            [0, 1, 2].map((L) => /* @__PURE__ */ s.jsxs("div", { className: "up-row up-row--filler", children: [
              /* @__PURE__ */ s.jsx("span", { className: "up-icon" }),
              /* @__PURE__ */ s.jsxs("div", { className: "up-main", children: [
                /* @__PURE__ */ s.jsx("span", { className: "up-initial" }),
                /* @__PURE__ */ s.jsxs("div", { className: "up-bars", children: [
                  /* @__PURE__ */ s.jsx(nt, { w: 120, h: 8, r: 4 }),
                  /* @__PURE__ */ s.jsx(nt, { w: 84, h: 8, r: 4 })
                ] })
              ] })
            ] }, L))
          ] })
        ] })
      ] })
    }
  );
}
async function q0(a) {
  await a.wait(600), a.mark("fill"), await a.set({ filled: !0 }), await a.wait(1600);
}
const J0 = [["W", 10], ["T", 11], ["F", 12], ["S", 13], ["S", 14], ["M", 15], ["T", 16]], Eo = 2, Sc = 5;
function b0({ width: a = 340, height: f = 210 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: a, height: f, initial: { filled: !1 }, poster: { filled: !0 }, play: "once", script: q0, className: "mw-access", children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "ac-card", children: [
    /* @__PURE__ */ s.jsxs("div", { className: "ac-who", children: [
      /* @__PURE__ */ s.jsx("span", { className: "ac-initial", children: "A" }),
      /* @__PURE__ */ s.jsx("b", { children: "Alex" }),
      /* @__PURE__ */ s.jsx("span", { children: "Sitter" })
    ] }),
    /* @__PURE__ */ s.jsxs("div", { className: "ac-strip", style: { "--first": Eo, "--span": Sc - Eo + 1 }, children: [
      /* @__PURE__ */ s.jsx("span", { className: "ac-range", "data-on": u.filled || void 0 }),
      J0.map(([x, k], S) => /* @__PURE__ */ s.jsxs("span", { className: "ac-day", "data-in": S >= Eo && S <= Sc || void 0, "data-on": u.filled || void 0, children: [
        /* @__PURE__ */ s.jsx("small", { children: x }),
        /* @__PURE__ */ s.jsx("b", { children: k })
      ] }, k))
    ] }),
    /* @__PURE__ */ s.jsxs("span", { className: "ac-chip", "data-on": u.filled || void 0, children: [
      /* @__PURE__ */ s.jsx(Xe, { name: "calendar-clock" }),
      "Access ends Dec 15"
    ] }),
    /* @__PURE__ */ s.jsxs("div", { className: "ac-filler", children: [
      /* @__PURE__ */ s.jsx(nt, { w: 140, h: 8, r: 4 }),
      /* @__PURE__ */ s.jsx(nt, { w: 90, h: 8, r: 4 })
    ] })
  ] }) });
}
function _o({ on: a, className: f, ...u }) {
  return /* @__PURE__ */ s.jsx("span", { ...u, className: `ss-toggle${f ? ` ${f}` : ""}`, "data-on": a || void 0, role: "switch", "aria-checked": a, children: /* @__PURE__ */ s.jsx("span", { className: "ss-toggle__knob" }) });
}
async function e1(a) {
  await a.wait(700), a.mark("allow"), await a.click("alex"), await a.set({ alex: !0 }), await a.wait(1500);
}
function Co({ initial: a, color: f, name: u, children: x }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "co-person", children: [
    /* @__PURE__ */ s.jsx("span", { className: "co-initial", style: { background: f }, children: a }),
    /* @__PURE__ */ s.jsx("b", { children: u }),
    x
  ] });
}
function t1({ width: a = 340, height: f = 210 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: a, height: f, initial: { alex: !1 }, poster: { alex: !0 }, play: "once", script: e1, cursor: { at: { x: a - 40, y: f - 20 }, style: "touch" }, className: "mw-codes", children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "co-card", children: [
    /* @__PURE__ */ s.jsxs("div", { className: "co-code", children: [
      /* @__PURE__ */ s.jsx(Xe, { name: "lock", className: "co-lock" }),
      /* @__PURE__ */ s.jsx("b", { children: "Door code" }),
      /* @__PURE__ */ s.jsx("span", { className: "co-dots", children: "••••" })
    ] }),
    /* @__PURE__ */ s.jsx(Co, { initial: "S", color: "var(--purple)", name: "Sam", children: /* @__PURE__ */ s.jsx(_o, { on: !0, className: "co-toggle" }) }),
    /* @__PURE__ */ s.jsx(Co, { initial: "A", color: "var(--teal)", name: "Alex", children: /* @__PURE__ */ s.jsx(_o, { on: u.alex, className: "co-toggle", "data-target": "alex" }) }),
    /* @__PURE__ */ s.jsx(Co, { initial: "J", color: "var(--pink)", name: "Jo", children: /* @__PURE__ */ s.jsx(_o, { on: !1, className: "co-toggle" }) }),
    /* @__PURE__ */ s.jsxs("div", { className: "co-person co-filler", children: [
      /* @__PURE__ */ s.jsx("span", { className: "co-initial" }),
      /* @__PURE__ */ s.jsx(nt, { w: 80, h: 8, r: 4 })
    ] })
  ] }) });
}
async function n1(a) {
  await a.wait(700), a.mark("call"), await a.click("call"), await a.set({ calling: !0 }), await a.wait(1600);
}
function Ro({ tile: a, name: f, sub: u, call: x, calling: k }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "so-row", children: [
    a,
    /* @__PURE__ */ s.jsxs("div", { className: "so-text", children: [
      /* @__PURE__ */ s.jsx("b", { children: f }),
      /* @__PURE__ */ s.jsx("span", { children: u })
    ] }),
    /* @__PURE__ */ s.jsx("span", { className: "so-call", "data-target": x ? "call" : void 0, "data-on": k || void 0, children: /* @__PURE__ */ s.jsx(Xe, { name: k ? "phone-ringing" : "phone" }) })
  ] });
}
function r1({ width: a = 370, height: f = 256 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: a, height: f, initial: { calling: !1 }, poster: { calling: !0 }, play: "once", script: n1, cursor: { at: { x: a - 60, y: f - 20 }, style: "touch" }, className: "mw-sos", children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "so-list", children: [
    /* @__PURE__ */ s.jsx(Ro, { tile: /* @__PURE__ */ s.jsx("span", { className: "so-tile so-tile--red", children: /* @__PURE__ */ s.jsx(Xe, { name: "cross-box" }) }), name: "Elm Street Vets", sub: "Okay to treat Milo" }),
    /* @__PURE__ */ s.jsx(Ro, { tile: /* @__PURE__ */ s.jsx("span", { className: "so-tile so-initial", style: { background: "var(--purple)" }, children: "S" }), name: "Sam Rivera", sub: "(555) 010-4821" }),
    /* @__PURE__ */ s.jsx(
      Ro,
      {
        tile: /* @__PURE__ */ s.jsx("span", { className: "so-tile so-tile--red", children: /* @__PURE__ */ s.jsx(Xe, { name: "siren-fill" }) }),
        name: "City Animal ER",
        sub: /* @__PURE__ */ s.jsx(lr, { children: u.calling ? "Calling…" : "24/7 · (555) 010-9900" }),
        call: !0,
        calling: u.calling
      }
    ),
    /* @__PURE__ */ s.jsxs("div", { className: "so-row so-filler", children: [
      /* @__PURE__ */ s.jsx("span", { className: "so-tile" }),
      /* @__PURE__ */ s.jsxs("div", { className: "so-bars", children: [
        /* @__PURE__ */ s.jsx(nt, { w: 110, h: 8, r: 4 }),
        /* @__PURE__ */ s.jsx(nt, { w: 72, h: 8, r: 4 })
      ] })
    ] }),
    /* @__PURE__ */ s.jsxs("div", { className: "so-row so-filler", children: [
      /* @__PURE__ */ s.jsx("span", { className: "so-tile" }),
      /* @__PURE__ */ s.jsxs("div", { className: "so-bars", children: [
        /* @__PURE__ */ s.jsx(nt, { w: 92, h: 8, r: 4 }),
        /* @__PURE__ */ s.jsx(nt, { w: 124, h: 8, r: 4 })
      ] })
    ] })
  ] }) });
}
async function l1(a) {
  await a.wait(700), a.mark("read"), await a.set({ read: !0 }), await a.wait(1500);
}
function i1({ width: a = 340, height: f = 210 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: a, height: f, initial: { read: !1 }, poster: { read: !0 }, play: "once", script: l1, className: "mw-device", children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "dv-note", children: [
    /* @__PURE__ */ s.jsxs("span", { className: "dv-badge", "data-on": u.read || void 0, children: [
      /* @__PURE__ */ s.jsx(Xe, { name: "shield-check" }),
      "Read on this phone"
    ] }),
    /* @__PURE__ */ s.jsx("p", { children: "Milo ~ 1 scoop am & pm" }),
    /* @__PURE__ */ s.jsx("p", { children: "walk before 9, he whines!" }),
    /* @__PURE__ */ s.jsx("p", { children: "spare key w/ Jo next door" })
  ] }) });
}
const s1 = {
  "claim-demo": E0,
  "gettingin-demo": R0,
  "home-demo": I0,
  "meet-demo": B0,
  "scan-demo": H0,
  "profile-demo": K0,
  "invite-demo": X0,
  "updates-demo": Z0,
  "access-demo": b0,
  "codes-demo": t1,
  "sos-demo": r1,
  "device-demo": i1
}, jc = (a) => ({ width: Math.round(a.clientWidth) || 360, height: Math.round(a.clientHeight) || 342 });
function o1({ el: a, Demo: f }) {
  const [u, x] = T.useState(() => jc(a));
  return T.useEffect(() => {
    const k = new ResizeObserver(() => x(jc(a)));
    return k.observe(a), () => k.disconnect();
  }, [a]), /* @__PURE__ */ s.jsx(f, { width: u.width, height: u.height });
}
const a1 = Promise.all(["450 16px Allo", "600 24px Caveat"].map((a) => document.fonts.load(a))).catch(() => {
});
Promise.race([a1, new Promise((a) => setTimeout(a, 1500))]).then(() => {
  for (const [a, f] of Object.entries(s1)) {
    const u = document.getElementById(a);
    u && Lf.createRoot(u).render(/* @__PURE__ */ s.jsx(o1, { el: u, Demo: f }));
  }
});
