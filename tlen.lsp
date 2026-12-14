(defun c:TLEN (/ ss i ent dxfType obj len meas total summary valStr html)
  (vl-load-com)
  (prompt "\nValaszd ki az osszeadando vonalakat, ivet, vonallancot vagy meretvonalat: ")
  (setq ss (ssget '((0 . "LINE,LWPOLYLINE,POLYLINE,ARC,ELLIPSE,SPLINE,DIMENSION"))))
  (if ss
    (progn
      (setq total 0.0)
      (setq i 0)
      (repeat (sslength ss)
        (setq ent (ssname ss i))
        (setq dxfType (cdr (assoc 0 (entget ent))))
        (setq len nil)
        (if (= dxfType "DIMENSION")
          (progn
            (setq obj (vlax-ename->vla-object ent))
            (if (vlax-property-available-p obj 'Measurement)
              (setq meas (vlax-get obj 'Measurement))
              (setq meas (cdr (assoc 42 (entget ent))))
            )
            (if (and meas (numberp meas))
              (setq len (abs meas))
            )
          )
          (progn
            (setq obj (vlax-ename->vla-object ent))
            (setq len (vlax-curve-getDistAtParam obj (vlax-curve-getEndParam obj)))
          )
        )
        (if len
          (setq total (+ total len))
        )
        (setq i (1+ i))
      )
      (setq valStr (rtos total 2 3))
      (setq summary (strcat "Kijelolt elemek szama: " (itoa (sslength ss))
                            " | Osszhossz: " valStr))

      ;; Masolas a vagolapra
      (setq html (vlax-create-object "htmlfile"))
      (if html
        (progn
          (vlax-invoke (vlax-get (vlax-get html 'ParentWindow) 'ClipboardData)
                       'SetData "Text" valStr)
          (vlax-release-object html)
          (setq summary (strcat summary " (vagolapra masolva)"))
        )
      )

      ;; Parancssor + felugro ablak (szovegablak/prompt history nelkul)
      (prompt (strcat "\n=== " summary " ==="))
      (alert summary)
    )
    (progn
      (prompt "\nNem valasztottal ki merheto elemet.")
      (alert "Nem valasztottal ki merheto elemet.")
    )
  )
  (princ)
)